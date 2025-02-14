import "package:flutter/material.dart";

class ThemeProvider with ChangeNotifier {
  bool _colorBlindMode = false;
  bool get colorBlindMode => _colorBlindMode;

  void toggleColorBlindMode(bool value) {
    _colorBlindMode = value;
    notifyListeners();
  }
}
