import "package:mysql_client/mysql_client.dart";

import "package:smart_fridge/database/db_convert.dart";
import "package:smart_fridge/models/base_db.dart";

// Fridge is like different for each different `smart` fridge
class Fridge extends BaseDbModel {
  const Fridge({required super.id, required this.name});
  final String name;

  // Optionally add in future: `headChefUserId`

  @override
  factory Fridge.fromDb(ResultSetRow row) => Fridge(
        id: DbConvert.getInt(row, "Id"),
        name: DbConvert.getStr(row, "Name"),
      );

  @override
  Map<String, dynamic> getDbValues() => {"Id": id, "Name": name};
}
