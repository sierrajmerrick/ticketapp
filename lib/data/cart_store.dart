import 'package:flutter/foundation.dart';

import '../models/show.dart';
import 'sample_shows.dart';

class CartItem {
  const CartItem({required this.show, required this.quantity});

  final Show show;
  final int quantity;

  double get total => show.price * quantity;
}

class CartStore extends ChangeNotifier {
  static const maxQuantity = 99;

  final Map<String, int> _quantities = {};

  List<CartItem> get items => sampleShows
      .where((show) => _quantities.containsKey(show.id))
      .map((show) => CartItem(show: show, quantity: _quantities[show.id]!))
      .toList(growable: false);

  int get itemCount =>
      _quantities.values.fold(0, (total, quantity) => total + quantity);

  double get total => items.fold(0, (amount, item) => amount + item.total);

  bool canAdd(Show show) => (_quantities[show.id] ?? 0) < maxQuantity;

  bool add(Show show) {
    if (!canAdd(show)) return false;

    _quantities.update(show.id, (quantity) => quantity + 1, ifAbsent: () => 1);
    notifyListeners();
    return true;
  }

  void setQuantity(Show show, int quantity) {
    if (quantity <= 0) {
      remove(show);
      return;
    }

    _quantities[show.id] = quantity;
    notifyListeners();
  }

  void remove(Show show) {
    if (_quantities.remove(show.id) != null) {
      notifyListeners();
    }
  }

  void clear() {
    if (_quantities.isNotEmpty) {
      _quantities.clear();
      notifyListeners();
    }
  }
}

final cartStore = CartStore();
