import "package:intl/intl.dart";
import "package:mysql_client/mysql_client.dart";

import "package:smart_fridge/database/db_convert.dart";
import "package:smart_fridge/models/base_db_model.dart";

class ExpiredFridgeItem extends BaseDbModel {
  const ExpiredFridgeItem({
    required super.id,
    required this.name,
    required this.expiration,
    required this.removal,
    required this.amount,
  });

  final String name;
  final DateTime expiration;
  final DateTime removal; // ~removed~?
  final int amount; // possibly double? like 10.5 liters of Milk

  // final String amountType?

  @override
  factory ExpiredFridgeItem.fromDb(ResultSetRow row) => ExpiredFridgeItem(
        id: DbConvert.getInt(row, "Id"),
        name: DbConvert.getStr(row, "Name"),
        expiration: DbConvert.getDate(row, "Expiration"),
        removal: DbConvert.getDate(row, "Removal"),
        amount: DbConvert.getInt(row, "Amount"),
      );

  @override
  Map<String, dynamic> getDbValues() => {
        "Id": id,
        "Name": name,
        "Expiration": DateFormat("yyyy-MM-dd").format(expiration),
        "Removal": DateFormat("yyyy-MM-dd").format(removal),
        "Amount": amount,
      };
}
