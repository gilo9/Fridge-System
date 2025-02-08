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
    required this.alertAmount,
    required this.amountType,
  });

  final int fridgeId;
  final String name;
  final DateTime expiredOn;
  final DateTime insertedOn;
  int amount; // not final to allow quick edits
  final int alertAmount;  // When reaches or below (less or equal) this amount - alert would be created for this product

  final AmountTypeEnum amountType;

  @override
  factory FridgeItem.fromDb(ResultSetRow row) => FridgeItem(
        id: DbConvert.getInt(row, "Id"),
        fridgeId: DbConvert.getInt(row, "FridgeId"),
        name: DbConvert.getStr(row, "Name"),
        expiredOn: DbConvert.getDate(row, "ExpiredOn"),
        insertedOn: DbConvert.getDate(row, "InsertedOn"),
        amount: DbConvert.getInt(row, "Amount"),
        alertAmount: DbConvert.getInt(row, "AlertAmount"),
        amountType: AmountTypeEnum.fromStr(DbConvert.getStr(row, "AmountType")),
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

enum AmountTypeEnum {
  kg,
  litres,
  units;

  @override
  String toString() {
    switch (this) {
      case AmountTypeEnum.kg: return "Kg";
      case AmountTypeEnum.litres: return "Litres";
      case AmountTypeEnum.units: return "Units";
    }
  }

  factory AmountTypeEnum.fromStr(String str) {
    switch (str) {
      case "Kg": return AmountTypeEnum.kg;
      case "Litres": return AmountTypeEnum.litres;
      case "Units": return AmountTypeEnum.units;
      default: throw ArgumentError();
    }
  }
}
