import "package:mysql_client/mysql_client.dart";

import "package:smart_fridge/database/db_convert.dart";
import "package:smart_fridge/models/base_db_model.dart";

class User extends BaseDbModel {
  const User({
    required super.id,
    required this.fridgeId,
    required this.email,
    required this.passwordHash,
    required this.role,
  });

  // Nullable because drivers not connected to a single fridge
  final int? fridgeId;
  final String email;
  final String passwordHash;
  final UserRole role;

  @override
  factory User.fromDb(ResultSetRow row) => User(
        id: DbConvert.getInt(row, "Id"),
        fridgeId: DbConvert.getNullableInt(row, "FridgeId"),
        email: DbConvert.getStr(row, "Email"),
        passwordHash: DbConvert.getStr(row, "PasswordHash"),
        role: UserRole.fromStr(DbConvert.getStr(row, "Role")),
      );

  @override
  Map<String, dynamic> getDbValues() => {
        "Id": id,
        "FridgeId": fridgeId,
        "Email": email,
        "PasswordHash": passwordHash,
        "Role": role.toString(),
      };
}

enum UserRole {
  headChef,
  chef,
  driver;

  @override
  String toString() {
    switch (this) {
      case UserRole.headChef:
        return "Head Chef";
      case UserRole.chef:
        return "Chef";
      case UserRole.driver:
        return "Driver";
    }
  }

  factory UserRole.fromStr(String str) {
    switch (str) {
      case "Head Chef":
        return UserRole.headChef;
      case "Chef":
        return UserRole.chef;
      case "Driver":
        return UserRole.driver;
      default:
        throw ArgumentError();
    }
  }
}
