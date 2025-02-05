import "package:intl/intl.dart";
import "package:mysql_client/mysql_client.dart";

import "package:smart_fridge/database/db_convert.dart";
import "package:smart_fridge/models/base_db.dart";

class ExpiredFridgeItem extends BaseDbModel {
  const ExpiredFridgeItem({
    required super.id,
    required this.fridgeId,
    required this.name,
    required this.expiredOn,
    required this.removal,
    required this.amount,
  });

  final int fridgeId;
  final String name;
  final DateTime expiredOn;
  final DateTime removal; // ~removed~?
  final int amount; // possibly double? like 10.5 liters of Milk

  // final String amountType?

  @override
  factory ExpiredFridgeItem.fromDb(ResultSetRow row) => ExpiredFridgeItem(
        id: DbConvert.getInt(row, "Id"),
        fridgeId: DbConvert.getInt(row, "FridgeId"),
        name: DbConvert.getStr(row, "Name"),
        expiredOn: DbConvert.getDate(row, "ExpiredOn"),
        removal: DbConvert.getDate(row, "Removal"),
        amount: DbConvert.getInt(row, "Amount"),
      );

  @override
  Map<String, dynamic> getDbValues() => {
        "Id": id,
        "FridgeId": fridgeId,
        "Name": name,
        "ExpiredOn": DateFormat("yyyy-MM-dd").format(expiredOn),
        "Removal": DateFormat("yyyy-MM-dd").format(removal),
        "Amount": amount,
      };
}
