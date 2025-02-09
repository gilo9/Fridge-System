import "package:intl/intl.dart";
import "package:mysql_client/mysql_client.dart";

import "package:smart_fridge/database/db_convert.dart";
import "package:smart_fridge/models/base_db_model.dart";

class FridgeItem extends BaseDbModel {
  FridgeItem({
    required super.id,
    required this.fridgeId,
    required this.name,
    required this.expiredOn,
    required this.insertedOn,
    required this.amount,
    required this.alertAmount,
    required this.amountType,
  });

  // TODO: use asserts or other to ensure non-negative `amount(s)`.

  final int fridgeId;
  final String name;
  final DateTime expiredOn;
  final DateTime insertedOn;
  int amount; // not final to allow quick edits

  // When reaches or below (less or equal) this amount - alert would be created for this product
  final int alertAmount;

  final AmountType amountType;

  @override
  factory FridgeItem.fromDb(ResultSetRow row) => FridgeItem(
        id: DbConvert.getInt(row, "Id"),
        fridgeId: DbConvert.getInt(row, "FridgeId"),
        name: DbConvert.getStr(row, "Name"),
        expiredOn: DbConvert.getDate(row, "ExpiredOn"),
        insertedOn: DbConvert.getDate(row, "InsertedOn"),
        amount: DbConvert.getInt(row, "Amount"),
        alertAmount: DbConvert.getInt(row, "AlertAmount"),
        amountType: AmountType.fromStr(DbConvert.getStr(row, "AmountType")),
      );

  @override
  Map<String, dynamic> getDbValues() => {
        "Id": id,
        "FridgeId": fridgeId,
        "Name": name,
        "ExpiredOn": DateFormat("yyyy-MM-dd").format(expiredOn),
        "InsertedOn": DateFormat("yyyy-MM-dd").format(insertedOn),
        "Amount": amount,
        "AlertAmount": alertAmount,
        "AmountType": amountType.toString(),
      };
}

enum AmountType {
  kg,
  litres,
  units;

  @override
  String toString() {
    switch (this) {
      case AmountType.kg:
        return "Kg";
      case AmountType.litres:
        return "Litres";
      case AmountType.units:
        return "Units";
    }
  }

  factory AmountType.fromStr(String str) {
    switch (str) {
      case "Kg":
        return AmountType.kg;
      case "Litres":
        return AmountType.litres;
      case "Units":
        return AmountType.units;
      default:
        throw ArgumentError();
    }
  }
}
