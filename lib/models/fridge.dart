import "package:mysql_client/mysql_client.dart";

import "package:smart_fridge/database/db_convert.dart";
import "package:smart_fridge/models/base_db_model.dart";

// Fridge is like different for each different `smart` fridge
class Fridge extends BaseDbModel {
  const Fridge({
    required super.id,
    required this.name,
    required this.address,
  });

  final String name;
  final String address;

  // Optionally add in future: `headChefUserId`

  @override
  factory Fridge.fromDb(ResultSetRow row) => Fridge(
        id: DbConvert.getInt(row, "Id"),
        name: DbConvert.getStr(row, "Name"),
        address: DbConvert.getStr(row, "Address"),
      );

  @override
  Map<String, dynamic> getDbValues() => {
        "Id": id,
        "Name": name,
        "Address": address,
      };
}
