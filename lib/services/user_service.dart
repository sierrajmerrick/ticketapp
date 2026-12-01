import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Create a profile if it doesn't exist.
  Future<void> ensureProfile(User user) async {
    final userRef = _db.collection('users').doc(user.uid);

    final snapshot = await userRef.get();

    if (snapshot.exists) {
      return;
    }

    await userRef.set({
      'email': user.email,
      'displayName': user.displayName ?? '',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Get a user's profile.
  Future<DocumentSnapshot<Map<String, dynamic>>> getProfile(String uid) async {
    return _db.collection('users').doc(uid).get();
  }

  // Listen for changes to a user's profile.
  Stream<DocumentSnapshot<Map<String, dynamic>>> watchProfile(String uid) {
    return _db.collection('users').doc(uid).snapshots();
  }

  Future<void> updateDisplayName(String uid, String displayName) async {
    await _db.collection('users').doc(uid).update({
      'displayName': displayName.trim(),
    });
  }
}
