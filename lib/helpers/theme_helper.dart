import "package:flutter/material.dart";

import "package:smart_fridge/theme.dart";
import "package:smart_fridge/storage/cache_storage.dart";

class ThemeHelper with ChangeNotifier {
  bool get isColorBlindMode {
    return CacheStorage.colorBlindMode;
  }

  ThemeData get theme {
    if (isColorBlindMode) {
      return AppTheme.colourBlindTheme;
    } else {
      return AppTheme.theme;
    }
  }

  void toggleColorBlindMode(bool enabled) {
    CacheStorage.colorBlindMode = enabled;
    notifyListeners();
  }

}