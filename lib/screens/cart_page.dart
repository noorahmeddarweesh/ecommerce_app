import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'checkout_page.dart'; 
import 'order_page.dart';

class CartPage extends StatelessWidget {
  const CartPage({Key? key}) : super(key: key);

  Future<void> _incrementQuantity(String uid, String docId, int current) async {
    final ref = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('cart')
        .doc(docId);
    await ref.update({'quantity': current + 1});
  }

  Future<void> _decrementOrRemove(String uid, String docId, int current) async {
    final ref = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('cart')
        .doc(docId);
    if (current > 1) {
      await ref.update({'quantity': current - 1});
    } else {
      await ref.delete();
    }
  }

  Future<void> _removeItem(String uid, String docId) async {
    final ref = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('cart')
        .doc(docId);
    await ref.delete();
  }

  Future<void> _checkout(BuildContext context, List<QueryDocumentSnapshot> docs) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    if (docs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cart is empty'), duration: Duration(seconds: 1)),
      );
      return;
    }

    try {
      double total = 0;
      final items = docs.map((d) {
        final data = d.data() as Map<String, dynamic>;
        final price = (data['price'] as num).toDouble();
        final qty = (data['quantity'] as num?)?.toInt() ?? 1;
        total += price * qty;
        return {
          'productId': d.id,
          'name': data['name'],
          'price': price,
          'imageUrl': data['imageUrl'],
          'quantity': qty,
        };
      }).toList();

      
      final orderRef = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('orders')
          .doc();
      await orderRef.set({
        'items': items,
        'total': total,
        'createdAt': FieldValue.serverTimestamp(),
      });
      final batch = FirebaseFirestore.instance.batch();
      for (var d in docs) {
        batch.delete(d.reference);
      }
      await batch.commit();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order placed successfully'), duration: Duration(seconds: 1)),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OrderPage()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Checkout error: $e'), duration: Duration(seconds: 2)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text('My Cart', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF6A11CB), Color(0xFF2575FC)]),
            ),
          ),
        ),
        body: const Center(child: Text('Please login to see cart')),
      );
    }

    final cartRef = FirebaseFirestore.instance.collection('users').doc(user.uid).collection('cart');

    return Scaffold(
      appBar: AppBar(
        title: Text('My Cart', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF6A11CB), Color(0xFF2575FC)]),
          ),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: StreamBuilder<QuerySnapshot>(
            stream: cartRef.snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final docs = snapshot.data?.docs ?? [];

              if (docs.isEmpty) {
                return Center(
                  child: Text('Your cart is empty', style: GoogleFonts.poppins(color: Colors.white)),
                );
              }
              double total = 0;
              for (var d in docs) {
                final data = d.data() as Map<String, dynamic>;
                final price = (data['price'] as num).toDouble();
                final qty = (data['quantity'] as num?)?.toInt() ?? 1;
                total += price * qty;
              }

              return Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: docs.length,
                      itemBuilder: (context, i) {
                        final d = docs[i];
                        final data = d.data() as Map<String, dynamic>;
                        final name = data['name'] ?? '';
                        final price = (data['price'] as num).toDouble();
                        final qty = (data['quantity'] as num?)?.toInt() ?? 1;
                        final imageUrl = data['imageUrl'] ?? '';

                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    imageUrl,
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        Container(width: 80, height: 80, color: Colors.grey[200], child: const Icon(Icons.image_not_supported)),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(name, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                                      const SizedBox(height: 6),
                                      Text('\$${price.toStringAsFixed(2)}', style: GoogleFonts.poppins(color: Colors.green)),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          // decrement
                                          InkWell(
                                            onTap: () => _decrementOrRemove(user.uid, d.id, qty),
                                            child: Container(
                                              padding: const EdgeInsets.all(6),
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(6),
                                                color: Colors.grey.shade200,
                                              ),
                                              child: const Icon(Icons.remove, size: 18),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text('$qty', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                                          const SizedBox(width: 8),
                                          // increment
                                          InkWell(
                                            onTap: () => _incrementQuantity(user.uid, d.id, qty),
                                            child: Container(
                                              padding: const EdgeInsets.all(6),
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(6),
                                                color: Colors.grey.shade200,
                                              ),
                                              child: const Icon(Icons.add, size: 18),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  children: [
                                    IconButton(
                                      onPressed: () => _removeItem(user.uid, d.id),
                                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
Container(
  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  decoration: BoxDecoration(
    color: Colors.white,
    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8)],
    borderRadius: const BorderRadius.only(
      topLeft: Radius.circular(16),
      topRight: Radius.circular(16),
    ),
  ),
  child: Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Total',
                style: GoogleFonts.poppins(
                    fontSize: 12, color: Colors.grey[600])),
            const SizedBox(height: 6),
            Text('\$${total.toStringAsFixed(2)}',
                style: GoogleFonts.poppins(
                    fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.orange,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onPressed: () {
          final items =
              docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
          final total = items.fold<double>(
            0.0,
            (sum, item) => sum + (item['price'] * (item['quantity'] ?? 1)),
          );

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CheckoutPage(items: items, total: total),
            ),
          );
        },
        child: Text('Checkout',
            style:
                GoogleFonts.poppins(fontWeight: FontWeight.w600)),
      ),
    ],
  ),
),

                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
