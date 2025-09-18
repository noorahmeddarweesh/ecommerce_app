import 'package:flutter/material.dart';

class ThemeProvider with ChangeNotifier {
  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  void toggleTheme([bool? value]) {
    _isDarkMode = value ?? !_isDarkMode;
    notifyListeners();
  }
}
