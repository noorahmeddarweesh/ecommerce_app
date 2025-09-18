import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/product.dart';

class CartProvider with ChangeNotifier {
  final Map<String, int> _quantities = {};

  Map<String, int> get quantities => {..._quantities};

  Future<String> addToCart(Product product) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 'not-logged-in';

    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('cart')
        .doc(product.id.toString());

    final snap = await docRef.get();

    if (snap.exists) {
      final currentQuantity = (snap.data()?['quantity'] as int?) ?? 1;
      await docRef.update({'quantity': currentQuantity + 1});
      _quantities[product.id.toString()] = currentQuantity + 1;
      notifyListeners();
      return 'updated';
    } else {
      // ✅ بدل ما نكتب Map يدوي، نستخدم toMap()
      await docRef.set(product.toMap()..['quantity'] = 1);
      _quantities[product.id.toString()] = 1;
      notifyListeners();
      return 'added';
    }
  }

  Future<void> removeFromCart(String productId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('cart')
        .doc(productId);
    await docRef.delete();
    _quantities.remove(productId);
    notifyListeners();
  }
}
