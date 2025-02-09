import "package:mysql_client/mysql_client.dart";

import "package:smart_fridge/database/db_convert.dart";
import "package:smart_fridge/models/base_db_model.dart";

class CurrentOrder extends BaseDbModel {
  CurrentOrder({
    required super.id,
    required this.fridgeId,
    required this.item,
    required this.amount,
  });

  final int fridgeId;
  final String item;
  int amount;

  @override
  factory CurrentOrder.fromDb(ResultSetRow row) => CurrentOrder(
        id: DbConvert.getInt(row, "Id"),
        fridgeId: DbConvert.getInt(row, "FridgeId"),
        item: DbConvert.getStr(row, "item"),
        amount: DbConvert.getInt(row, "Amount"),
      );

  @override
  Map<String, dynamic> getDbValues() => {
        "Id": id,
        "FridgeId": fridgeId,
        "ItemList": item,
        "Amount": amount,
      };
}
