import 'dart:async'; 
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/product.dart';

class ProductDetailsPage extends StatefulWidget {
  final Product product;

  const ProductDetailsPage({super.key, required this.product});

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  String _message = "";
  Color _messageColor = Colors.black;
  Timer? _timer; 
  void _showMessage(String message, Color color) {
    setState(() {
      _message = message;
      _messageColor = color;
    });
   
    _timer?.cancel();
  
    _timer = Timer(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _message = "";
        });
      }
    });
  }

  Future<void> _addToCart() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final cartRef = FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .collection("cart")
        .doc(widget.product.id.toString());

    final doc = await cartRef.get();

    if (doc.exists) {
      final currentQuantity = doc["quantity"] ?? 1;
      await cartRef.update({"quantity": currentQuantity + 1});
      _showMessage("🛒 Quantity updated in Cart!", Colors.green);
    } else {
      await cartRef.set({
        "name": widget.product.name,
        "price": widget.product.price,
        "imageUrl": widget.product.imageUrl,
        "quantity": 1,
      });
      _showMessage("✅ Added to Cart!", Colors.green);
    }
  }

  Future<void> _addToWishlist() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final favRef = FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .collection("wishlist")
        .doc(widget.product.id.toString());

    final doc = await favRef.get();

    if (doc.exists) {
      _showMessage("⚠️ Already in Wishlist!", Colors.orange);
    } else {
      await favRef.set({
        "name": widget.product.name,
        "price": widget.product.price,
        "imageUrl": widget.product.imageUrl,
      });
      _showMessage("❤️ Added to Wishlist!", Colors.pink);
    }
  }

  @override
  void dispose() {
    _timer?.cancel(); 
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 🔹 AppBar
      appBar: AppBar(
        backgroundColor: const Color(0xFF6A11CB),
        title: Text(
          widget.product.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // 🔹 Body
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
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Image.network(
                          widget.product.imageUrl,
                          height: 250,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.broken_image,
                            size: 100,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                     
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(25),
                            topRight: Radius.circular(25),
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 8,
                              offset: Offset(0, -3),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.product.name,
                              style: GoogleFonts.poppins(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              "\$${widget.product.price}",
                              style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: Colors.green,
                              ),
                            ),
                            const SizedBox(height: 15),
                            Text(
                              widget.product.description,
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(height: 30),
                        
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.orange,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 12),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    onPressed: _addToCart,
                                    icon: const Icon(Icons.shopping_cart),
                                    label: const Text("Add to Cart"),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          const Color.fromARGB(255, 221, 109, 146),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 12),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    onPressed: _addToWishlist,
                                    icon: const Icon(Icons.favorite_border),
                                    label: const Text("Add to Wishlist"),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 15),

                            // 🔹 Temporary message
                            if (_message.isNotEmpty)
                              Center(
                                child: Text(
                                  _message,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: _messageColor,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
