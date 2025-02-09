abstract class InAppStorage {
  // TODO: Unset values during logout

  static int? fridgeId;
  static int? userId;
  // Other local data like logged user could also be stored here

  static void reset() {
    fridgeId = null;
    userId = null;
  }
}
