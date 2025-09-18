import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ProductProvider with ChangeNotifier {
  List<Map<String, String>> _categories = [];
  List<Product> _products = [];
  bool _isLoading = false;

  List<Map<String, String>> get categories => _categories;
  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  Future<void> fetchCategories() async {
    const url = "https://dummyjson.com/products/categories";
    try {
      debugPrint("🔄 Fetching categories...");
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        debugPrint("📥 Categories Response: ${response.statusCode}");
        debugPrint("✅ Raw categories: $data");

        _categories = [
          {"name": "All Products", "slug": "all"}
        ];

        for (var item in data) {
          if (item is Map<String, dynamic>) {
            _categories.add({
              "name": item["name"] ?? item["slug"],
              "slug": item["slug"],
            });
          } else if (item is String) {
            _categories.add({
              "name": item[0].toUpperCase() + item.substring(1),
              "slug": item,
            });
          }
        }

        debugPrint("✅ Processed categories: $_categories");
        notifyListeners();
      } else {
        throw Exception("Failed to fetch categories");
      }
    } catch (e) {
      debugPrint("❌ fetchCategories error: $e");
    }
  }

  Future<void> fetchProducts() async {
    _isLoading = true;
    notifyListeners();

    const url = "https://dummyjson.com/products";
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        debugPrint("📥 Products Response: ${response.statusCode}");
        _products = (data['products'] as List)
            .map((item) => Product.fromJson(item))
            .toList();
        debugPrint("✅ Products fetched: ${_products.length}");
      } else {
        throw Exception("Failed to fetch products");
      }
    } catch (e) {
      debugPrint("❌ fetchProducts error: $e");
      _products = [];
    }

    _isLoading = false;
    notifyListeners();
  }
  Future<void> fetchProductsByCategory(String categorySlug) async {
    debugPrint("👉 Selected category: $categorySlug");

    if (categorySlug == "all") {
      return fetchProducts();
    }

    _isLoading = true;
    notifyListeners();

    final url =
        "https://dummyjson.com/products/category/${Uri.encodeComponent(categorySlug)}";
    try {
      debugPrint("🔄 Fetching products for category: $categorySlug");
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _products = (data['products'] as List)
            .map((item) => Product.fromJson(item))
            .toList();
        debugPrint("✅ Products fetched by category ($categorySlug): ${_products.length}");
      } else {
        throw Exception("Failed to fetch products by category");
      }
    } catch (e) {
      debugPrint("❌ fetchProductsByCategory error: $e");
      _products = [];
    }

    _isLoading = false;
    notifyListeners();
  }
}
