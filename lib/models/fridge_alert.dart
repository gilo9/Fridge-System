import "package:mysql_client/mysql_client.dart";

import "package:smart_fridge/database/db_convert.dart";
import "package:smart_fridge/models/base_db_model.dart";

class FridgeAlert extends BaseDbModel {
  FridgeAlert({
    required super.id,
    required this.fridgeId,
    required this.fridgeItemId,
    required this.status,
  });

  final int fridgeId;
  final int fridgeItemId;
  final AlertStatus status;

  @override
  factory FridgeAlert.fromDb(ResultSetRow row) => FridgeAlert(
        id: DbConvert.getInt(row, "Id"),
        fridgeId: DbConvert.getInt(row, "FridgeId"),
        fridgeItemId: DbConvert.getInt(row, "FridgeItemId"),
        status: AlertStatus.fromStr(DbConvert.getStr(row, "Status")),
      );

  @override
  Map<String, dynamic> getDbValues() => {
        "Id": id,
        "FridgeId": fridgeId,
        "fridgeItemId": fridgeItemId,
        "Status": status.toString(),
      };
}

// Alert status Explained:
/// `Active` - Alert is create and Active
/// `Delivering` - Head Chef seen an alert and there is a purchase request created for it
/// `Fulfilled` - Driver delivered the order that contain the required food (another option is to remove the Alert from DB)
enum AlertStatus {
  active,
  delivering,
  fulfilled;

  @override
  String toString() {
    switch (this) {
      case AlertStatus.active: return "Active";
      case AlertStatus.delivering: return "Delivering";
      case AlertStatus.fulfilled: return "Fulfilled";
    }
  }

  factory AlertStatus.fromStr(String str) {
    switch (str) {
      case "Active": return AlertStatus.active;
      case "Delivering": return AlertStatus.delivering;
      case "Fulfilled": return AlertStatus.fulfilled;
      default: throw ArgumentError();
    }
  }
}
