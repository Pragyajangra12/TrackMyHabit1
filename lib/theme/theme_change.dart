import 'package:flutter/material.dart';

class ThemeChange with ChangeNotifier {
  bool _isDarkMode;

  ThemeChange({bool isDarkMode = false}) : _isDarkMode = isDarkMode;

  bool get isDarkMode => _isDarkMode;

  ThemeMode get currentTheme => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  ThemeMode get currentThemeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;


  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }
}
