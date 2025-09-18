import 'package:flutter/material.dart';

class AuthProvider with ChangeNotifier {
  bool _isLoggedIn = false;

  bool get isLoggedIn => _isLoggedIn;

  // تسجيل الدخول (مؤقت لحد Firebase)
  void login() {
    _isLoggedIn = true;
    notifyListeners();
  }

  // تسجيل الخروج
  void logout() {
    _isLoggedIn = false;
    notifyListeners();
  }
}
