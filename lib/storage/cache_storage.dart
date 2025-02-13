abstract class CacheStorage {
  // TODO: Unset values during logout

  static int? fridgeId;
  static int? userId;

  // Not very useful for now..
  static Map<int, String> driverCacheCodes = {};

  // Other local data like logged user could also be stored here

  // Preferences
  static bool colorBlindMode = false;

  static void reset() {
    fridgeId = null;
    userId = null;
    driverCacheCodes.clear();
    colorBlindMode = false;
  }
}
