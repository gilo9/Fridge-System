import "package:mysql_client/mysql_client.dart";

import "package:smart_fridge/database/db_convert.dart";
import "package:smart_fridge/models/base_db_model.dart";

class Order extends BaseDbModel {
  const Order({
    required super.id,
    required this.fridgeId,
    required this.itemList,
    required this.deliveredItemList,
    required this.orderDate,
    required this.deliveredDate,
    required this.driverId,
    required this.status,
  });

  final int fridgeId;

  // ItemList & DeliveredItemList is using `jsonEncode` list of OrderItems
  final String itemList;
  final String deliveredItemList;

  final DateTime orderDate;
  final DateTime? deliveredDate;
  final int? driverId; // Set to driver's id when order becomes assigned
  final OrderStatus status;

  @override
  factory Order.fromDb(ResultSetRow row) => Order(
        id: DbConvert.getInt(row, "Id"),
        fridgeId: DbConvert.getInt(row, "FridgeId"),
        itemList: DbConvert.getStr(row, "ItemList"),
        deliveredItemList: DbConvert.getStr(row, "DeliveredItemList"),
        orderDate: DbConvert.getDate(row, "OrderDate"),
        deliveredDate: DbConvert.getNullableDate(row, "DeliveredDate"),
        driverId: DbConvert.getNullableInt(row, "DriverId"),
        status: OrderStatus.fromStr(DbConvert.getStr(row, "Status")),
      );

  @override
  Map<String, dynamic> getDbValues() => {
        "Id": id,
        "FridgeId": fridgeId,
        "ItemList": itemList,
        "DeliveredItemList": deliveredItemList,
        "OrderDate": DbConvert.getStrDate(orderDate),
        "DeliveredDate": DbConvert.getStrNullableDate(deliveredDate),
        "DriverId": driverId,
        "Status": status.toString(),
      };
}

enum OrderStatus {
  created,
  assigned,
  delivered;

  // TODO: possibly add `cancelled` in future

  @override
  String toString() {
    switch (this) {
      case OrderStatus.created:
        return "Created";
      case OrderStatus.assigned:
        return "Assigned";
      case OrderStatus.delivered:
        return "Delivered";
    }
  }

  factory OrderStatus.fromStr(String str) {
    switch (str) {
      case "Created":
        return OrderStatus.created;
      case "Assigned":
        return OrderStatus.assigned;
      case "Delivered":
        return OrderStatus.delivered;
      default:
        throw ArgumentError();
    }
  }
}
