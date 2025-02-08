import "package:mysql_client/mysql_client.dart";

import "package:smart_fridge/database/db_convert.dart";
import "package:smart_fridge/models/base_db.dart";

class User extends BaseDbModel {
  const User({
    required super.id,
    required this.fridgeId,
    required this.email,
    required this.passwordHash,
  });

  final int fridgeId;
  final String email;
  final String passwordHash;

  @override
  factory User.fromDb(ResultSetRow row) => User(
        id: DbConvert.getInt(row, "Id"),
        fridgeId: DbConvert.getInt(row, "FridgeId"),
        email: DbConvert.getStr(row, "Email"),
        passwordHash: DbConvert.getStr(row, "PasswordHash"),
      );

  @override
  Map<String, dynamic> getDbValues() => {
        "Id": id,
        "FridgeId": fridgeId,
        "Email": email,
        "PasswordHash": passwordHash,
      };
}
