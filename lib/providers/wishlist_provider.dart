import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/product.dart';

class WishlistProvider with ChangeNotifier {
  final Set<String> _ids = {};

  Set<String> get ids => {..._ids};

  Future<String> addToWishlist(Product product) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 'not-logged-in';

    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('wishlist')
        .doc(product.id.toString());

    final snap = await docRef.get();
    if (snap.exists) {
      return 'exists';
    } else {
      await docRef.set(product.toMap());
      _ids.add(product.id.toString());
      notifyListeners();
      return 'added';
    }
  }

  Future<void> removeFromWishlist(String productId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('wishlist')
        .doc(productId)
        .delete();
    _ids.remove(productId);
    notifyListeners();
  }
}
