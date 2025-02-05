import "package:intl/intl.dart";
import "package:mysql_client/mysql_client.dart";

import "package:smart_fridge/database/db_convert.dart";
import "package:smart_fridge/models/base_db.dart";

class FridgeItem extends BaseDbModel {
  FridgeItem({
    required super.id,
    required this.fridgeId,
    required this.name,
    required this.expiredOn,
    required this.insertedOn,
    required this.amount,
    required this.isLitres,
  });

  final int fridgeId;
  final String name;
  final DateTime expiredOn;
  final DateTime insertedOn;
  int amount; // not final to allow quick edits

  // If `isLitres` is true, use 'litres' else use 'kg'
  final bool isLitres;
  String get amountType => isLitres ? "litres" : "kg";

  @override
  factory FridgeItem.fromDb(ResultSetRow row) => FridgeItem(
        id: DbConvert.getInt(row, "Id"),
        fridgeId: DbConvert.getInt(row, "FridgeId"),
        name: DbConvert.getStr(row, "Name"),
        expiredOn: DbConvert.getDate(row, "ExpiredOn"),
        insertedOn: DbConvert.getDate(row, "InsertedOn"),
        amount: DbConvert.getInt(row, "Amount"),
        isLitres: DbConvert.getBool(row, "IsLitres"),
      );

  @override
  Map<String, dynamic> getDbValues() => {
        "Id": id,
        "FridgeId": fridgeId,
        "Name": name,
        "ExpiredOn": DateFormat("yyyy-MM-dd").format(expiredOn),
        "InsertedOn": DateFormat("yyyy-MM-dd").format(insertedOn),
        "Amount": amount,
        "IsLitres": isLitres,
      };
}
