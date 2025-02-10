import "package:flutter/material.dart";

import "package:smart_fridge/theme.dart";
import "package:smart_fridge/storage/in_app_storage.dart";

class ThemeHelper with ChangeNotifier {
  bool get isColorBlindMode {
    return InAppStorage.colorBlindMode;
  }

  ThemeData get theme {
    if (isColorBlindMode) {
      return AppTheme.colourBlindTheme;
    } else {
      return AppTheme.theme;
    }
  }

  void toggleColorBlindMode(bool enabled) {
    InAppStorage.colorBlindMode = enabled;
    notifyListeners();
  }

}