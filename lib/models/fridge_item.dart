import "package:intl/intl.dart";
import "package:mysql_client/mysql_client.dart";
import "package:smart_fridge/database/db_convert.dart";
import "package:smart_fridge/models/base_db_model.dart";

class FridgeItem extends BaseDbModel {
  FridgeItem({
    required super.id,
    required this.name,
    required this.expiration,
    required this.inserted,
    required this.amount,
  });

  final String name;
  final DateTime expiration;
  final DateTime inserted;
  final int amount; // possibly double? like 10.5 liters of Milk

  // final String amountType?

  @override
  factory FridgeItem.fromDb(ResultSetRow row) => FridgeItem(
        id: DbConvert.getInt(row, "Id"),
        name: DbConvert.getStr(row, "Name"),
        expiration: DbConvert.getDate(row, "Expiration"),
        inserted: DbConvert.getDate(row, "Inserted"),
        amount: DbConvert.getInt(row, "Amount"),
      );

  @override
  Map<String, dynamic> getDbValues() => {
        "Id": id,
        "Name": name,
        "Expiration": DateFormat("yyyy-MM-dd").format(expiration),
        "Inserted": DateFormat("yyyy-MM-dd").format(inserted),
        "Amount": amount
      };
}
