import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/cart_item.dart';

class CartService extends ChangeNotifier {
  CartService._() {
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen(
      _onAuthChanged,
    );
  }

  static final CartService instance = CartService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Guest cart (temporary, in memory).
  final Map<String, CartItem> _guestItems = {};

  // Cart currently displayed.
  List<CartItem> _items = [];

  String? _activeUid;
  bool _isLoading = true;
  String? _error;
  int _generation = 0;

  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _cartSubscription;

  Future<void> _pendingWrites = Future.value();

  List<CartItem> get items => List.unmodifiable(_items);

  bool get isEmpty => _items.isEmpty;
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get totalTickets =>
      _items.fold(0, (total, item) => total + item.quantity);

  double get totalPrice =>
      _items.fold(0.0, (total, item) => total + item.subtotal);

  CollectionReference<Map<String, dynamic>> _cartRef(String uid) {
    return _db.collection('users').doc(uid).collection('cart');
  }

  CartItem _copyItem(CartItem item) {
    return CartItem(
      showId: item.showId,
      title: item.title,
      unitPrice: item.unitPrice,
      quantity: item.quantity,
    );
  }

  void _showGuestCart() {
    _items = _guestItems.values.map(_copyItem).toList();
    notifyListeners();
  }

  void _reportError(Object error) {
    debugPrint('Cart error: $error');
    _error = 'Unable to synchronize your cart with Firestore.';
    notifyListeners();
  }

  // Runs writes sequentially to preserve their order.
  void _scheduleWrite(String uid, Future<void> Function() action) {
    _pendingWrites = _pendingWrites
        .then((_) async {
          if (_activeUid != uid ||
              FirebaseAuth.instance.currentUser?.uid != uid) {
            return;
          }

          await action();
        })
        .catchError((Object error) {
          _reportError(error);
        });
  }

  // Detect login, logout, or a different account.
  Future<void> _onAuthChanged(User? user) async {
    final generation = ++_generation;
    final uid = user?.uid;

    _activeUid = uid;
    _error = null;
    _isLoading = true;
    _items = [];
    notifyListeners();

    await _cartSubscription?.cancel();
    _cartSubscription = null;

    if (generation != _generation) return;

    if (uid == null) {
      _isLoading = false;
      _showGuestCart();
      return;
    }

    // Move the guest cart into the signed-in account.
    try {
      await _mergeGuestCart(uid);
    } catch (error) {
      if (generation != _generation) return;
      _reportError(error);
    }

    if (generation != _generation) return;

    // Listen for changes in the saved cart.
    _cartSubscription = _cartRef(uid).snapshots().listen(
      (snapshot) {
        if (generation != _generation) return;

        _items = snapshot.docs.map((doc) {
          final data = doc.data();

          return CartItem(
            showId: doc.id,
            title: data['title'] as String,
            unitPrice: (data['unitPrice'] as num).toDouble(),
            quantity: (data['quantity'] as num).toInt(),
          );
        }).toList();

        _isLoading = false;
        notifyListeners();
      },
      onError: (Object error) {
        if (generation != _generation) return;

        _isLoading = false;
        _reportError(error);
      },
    );
  }

  // Merge tickets added before logging in.
  Future<void> _mergeGuestCart(String uid) async {
    final guestCopy = _guestItems.values.map(_copyItem).toList();

    if (guestCopy.isEmpty) return;

    for (final item in guestCopy) {
      // Do not transfer tickets to another account
      // if the session changed in the meantime.
      if (_activeUid != uid || FirebaseAuth.instance.currentUser?.uid != uid) {
        return;
      }

      await _addToFirestore(uid, item);

      _guestItems.remove(item.showId);
    }
  }

  Future<void> _addToFirestore(String uid, CartItem item) async {
    final ref = _cartRef(uid).doc(item.showId);

    await _db.runTransaction<void>((transaction) async {
      final snapshot = await transaction.get(ref);

      final existingQuantity =
          (snapshot.data()?['quantity'] as num?)?.toInt() ?? 0;

      final newQuantity = existingQuantity + item.quantity;

      if (newQuantity > 20) {
        throw StateError('Maximum 20 tickets per show.');
      }

      transaction.set(ref, {
        'title': item.title,
        'quantity': newQuantity,
        'unitPrice': item.unitPrice,
      });
    });
  }

  // Add a ticket to the cart.
  void addItem(CartItem item) {
    if (item.quantity <= 0 ||
        item.quantity > 20 ||
        item.unitPrice < 0 ||
        item.unitPrice > 100000 ||
        item.title.isEmpty ||
        item.title.length > 200) {
      _reportError('Invalid cart item.');
      return;
    }

    final uid = _activeUid;

    if (uid == null) {
      final existing = _guestItems[item.showId];

      final newQuantity = (existing?.quantity ?? 0) + item.quantity;

      if (newQuantity > 20) {
        _reportError('Maximum 20 tickets per show.');
        return;
      }

      _guestItems[item.showId] = CartItem(
        showId: item.showId,
        title: item.title,
        unitPrice: item.unitPrice,
        quantity: newQuantity,
      );

      _showGuestCart();
      return;
    }

    _scheduleWrite(uid, () => _addToFirestore(uid, item));
  }

  // Remove all tickets for one show.
  void removeItem(String showId) {
    final uid = _activeUid;

    if (uid == null) {
      _guestItems.remove(showId);
      _showGuestCart();
      return;
    }

    _scheduleWrite(uid, () => _cartRef(uid).doc(showId).delete());
  }

  // Change ticket quantity.
  void updateQuantity(String showId, int quantity) {
    if (quantity <= 0) {
      removeItem(showId);
      return;
    }

    if (quantity > 20) {
      _reportError('Maximum 20 tickets per show.');
      return;
    }

    final uid = _activeUid;

    if (uid == null) {
      final item = _guestItems[showId];

      if (item != null) {
        item.quantity = quantity;
        _showGuestCart();
      }

      return;
    }

    _scheduleWrite(
      uid,
      () => _cartRef(uid).doc(showId).update({'quantity': quantity}),
    );
  }

  // Clear all tickets.
  void clearCart() {
    final uid = _activeUid;

    if (uid == null) {
      _guestItems.clear();
      _showGuestCart();
      return;
    }

    _scheduleWrite(uid, () async {
      final snapshot = await _cartRef(uid).get();

      final batch = _db.batch();

      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _cartSubscription?.cancel();
    super.dispose();
  }
}
