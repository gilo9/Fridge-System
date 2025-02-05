import "package:mysql_client/mysql_client.dart";

import "package:smart_fridge/database/db_convert.dart";
import "package:smart_fridge/models/base_db.dart";

class User extends BaseDbModel {
  const User({required super.id, required this.fridgeId, required this.name});

  final int fridgeId;
  final String name;

  @override
  factory User.fromDb(ResultSetRow row) => User(
        id: DbConvert.getInt(row, "Id"),
        fridgeId: DbConvert.getInt(row, "FridgeId"),
        name: DbConvert.getStr(row, "Name"),
      );

  @override
  Map<String, dynamic> getDbValues() => {"Id": id, "FridgeId": fridgeId, "Name": name};
}
