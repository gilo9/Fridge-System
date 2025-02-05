import "package:intl/intl.dart";
import "package:mysql_client/mysql_client.dart";

import "package:smart_fridge/database/db_convert.dart";
import "package:smart_fridge/models/base_db.dart";

class Order extends BaseDbModel {
  const Order({
    required super.id,
    required this.fridgeId,
    required this.itemList,
    required this.orderDate,
  });

  final int fridgeId;
  final String itemList;
  final DateTime orderDate;

  @override
  factory Order.fromDb(ResultSetRow row) => Order(
        id: DbConvert.getInt(row, "Id"),
        fridgeId: DbConvert.getInt(row, "FridgeId"),
        itemList: DbConvert.getStr(row, "ItemList"),
        orderDate: DbConvert.getDate(row, "OrderDate"),
      );

  @override
  Map<String, dynamic> getDbValues() => {
        "Id": id,
        "FridgeId": fridgeId,
        "ItemList": itemList,
        "OrderDate": DateFormat("yyyy-MM-dd").format(orderDate),
      };
}
