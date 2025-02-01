import "package:intl/intl.dart";
import "package:mysql_client/mysql_client.dart";
import "package:smart_fridge/database/db_convert.dart";
import "package:smart_fridge/models/base_db_model.dart";

class CurrentOrder extends BaseDbModel {
  CurrentOrder({
    required super.id,
    required this.item,
    required this.amount,
  });

  final String item;
  final int amount;


  @override
  factory CurrentOrder.fromDb(ResultSetRow row) => CurrentOrder(
        id: DbConvert.getInt(row, "Id"),
        item: DbConvert.getStr(row, "item"),
        amount: DbConvert.getInt(row, "Amount")

      );

  @override
  Map<String, dynamic> getDbValues() => {
        "Id": id,
        "itemList": item,
        "Amount": amount

  };
}
