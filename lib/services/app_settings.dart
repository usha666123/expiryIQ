import 'package:flutter/material.dart';

class AppSettings extends ChangeNotifier {
  bool darkMode = false;

  void toggleTheme(bool value) {
    darkMode = value;
    notifyListeners();
  }
}