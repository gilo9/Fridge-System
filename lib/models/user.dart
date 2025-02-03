import "package:mysql_client/mysql_client.dart";

import "package:smart_fridge/database/db_convert.dart";
import "package:smart_fridge/models/base_db_model.dart";

class User extends BaseDbModel {
  const User({required super.id, required this.name});

  final String name;

  @override
  factory User.fromDb(ResultSetRow row) => User(
        id: DbConvert.getInt(row, "Id"),
        name: DbConvert.getStr(row, "Name"),
      );

  @override
  Map<String, dynamic> getDbValues() => {"Id": id, "Name": name};
}
