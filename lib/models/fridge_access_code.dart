import "package:mysql_client/mysql_client.dart";

import "package:smart_fridge/database/db_convert.dart";
import "package:smart_fridge/models/base_db_model.dart";

class FridgeAccessCode extends BaseDbModel {
  FridgeAccessCode({
    required super.id,
    required this.fridgeId,
    required this.orderId,
    required this.accessCode,
    required this.validUntil,
    required this.driverId,
  });

  final int fridgeId;
  final int orderId;
  final String accessCode;
  final DateTime validUntil;
  final int driverId;

  @override
  factory FridgeAccessCode.fromDb(ResultSetRow row) => FridgeAccessCode(
        id: DbConvert.getInt(row, "Id"),
        fridgeId: DbConvert.getInt(row, "FridgeId"),
        orderId: DbConvert.getInt(row, "OrderId"),
        accessCode: DbConvert.getStr(row, "AccessCode"),
        validUntil: DbConvert.getDate(row, "ValidUntil"),
        driverId: DbConvert.getInt(row, "DriverId"),
      );

  @override
  Map<String, dynamic> getDbValues() => {
        "Id": id,
        "FridgeId": fridgeId,
        "OrderId": orderId,
        "AccessCode": accessCode,
        "ValidUntil": DbConvert.getStrDateTime(validUntil),
        "DriverId": driverId,
      };
}
