// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import "package:flutter_test/flutter_test.dart";

import "package:smart_fridge/storage/cache_storage.dart";
import "package:smart_fridge/database/db_configs.dart";
import "package:smart_fridge/database/db_where_stmt.dart";
import "package:smart_fridge/database/smart_database.dart";
import "package:smart_fridge/models/fridge.dart";
import "package:smart_fridge/models/user.dart";
import "package:smart_fridge/models/fridge_item.dart";
import "package:smart_fridge/models/fridge_alert.dart";
import "package:smart_fridge/models/order.dart";

// Currently to be performed on an empty database
void main() {
  const dbIp = String.fromEnvironment("DB_IP");

  CacheStorage.fridgeId = 1;
  SmartDatabase.configs =
      DbConfigs(databaseIp: dbIp.isNotEmpty ? dbIp : "192.168.0.25");

  group("Add to Table", () {
    test("Add to Fridge Table", () async {
      final newFridge = Fridge(
        id: CacheStorage.fridgeId!,
        name: "Round Oak",
        address: "The Road",
      );
      final success = await SmartDatabase.insertData(newFridge);

      expect(success, 1);
    });
    test("Add to Users Table", () async {
      final newUser = User(
        id: 0,
        fridgeId: CacheStorage.fridgeId!,
        email: "driver3@drive.com",
        passwordHash: "",
        role: UserRole.driver,
      );
      final success = await SmartDatabase.insertData(newUser);

      expect(success, 1);
    });
    test("Add to Item Table", () async {
      final now = DateTime.now();
      final newItem = FridgeItem(
        id: 3,
        fridgeId: CacheStorage.fridgeId!,
        name: "Steak",
        expiredOn: now.add(Duration(days: 3)),
        insertedOn: now,
        amount: 10,
        alertAmount: 3,
        amountType: AmountType.kg,
      );
      final success = await SmartDatabase.insertData(newItem);

      expect(success, 3);
    });
    test("Add to Fridge Alerts Table", () async {
      final expiredItem = FridgeAlert(
        id: 3,
        fridgeId: CacheStorage.fridgeId!,
        fridgeItemId: 3,
        status: AlertStatus.active,
      );
      final success = await SmartDatabase.insertData(expiredItem);

      expect(success, 3);
    });
    test("Add to Orders Table", () async {
      final now = DateTime.now();
      final newOrder = Order(
        id: 0,
        fridgeId: CacheStorage.fridgeId!,
        itemList: "Steak.10,Potatoes.40,ChickenBreast.20,Carrots.30",
        deliveredItemList: "",
        orderDate: now,
        driverId: 1,
        status: OrderStatus.assigned,
        deliveredDate: now.add(Duration(days: 3)),
      );
      final success = await SmartDatabase.insertData(newOrder);

      expect(success, 1);
    });
  });
  group("Get Function", () {
    test("Get from Table", () async {
      List<Fridge> fridgeCheck = [
        Fridge(id: 1, name: "Round Oak", address: "Tollhouse Way")
      ];

      // Get all items with id > 0
      List<Fridge> items = await SmartDatabase.getData<Fridge>({
        // Fridge.id
        "Id": DbWhereStmt(
          condition: DatabaseWhereConditionEnum.and,
          action: DatabaseWhereActionEnum.more,
          target: 0,
        ),
      });

      expect (fridgeCheck.firstOrNull?.name == items.firstOrNull?.name, true);
    });
    test("No Where Clause", () async {
      expect(() async => await SmartDatabase.getData<Fridge>({}),
          throwsA(isA<Exception>()));
    });
    test("Get Nothing from Table", () async {
      // Get all items with id < 0
      List<Fridge> items = await SmartDatabase.getData<Fridge>({
        // Fridge.id
        "Id": DbWhereStmt(
          condition: DatabaseWhereConditionEnum.and,
          action: DatabaseWhereActionEnum.less,
          target: 0,
        ),
      });

      expect(items.isEmpty, true);
    });
  });
  group("Update Single Attribute", () {
    test("Update single Name", () async {
      final success =
          await SmartDatabase.updateSingleAttr<Fridge>(1, "The Mount", "Name");

      expect(success, true);
    });
    test("Update non-existent single Name", () async {
      final success =
          await SmartDatabase.updateSingleAttr<Fridge>(4, "The Mount", "Name");

      expect(success, false);
    });
  });
  group("Update Table Data", () {
    test("Update table data", () async {
      final success = await SmartDatabase.updateData<Fridge>(
          Fridge(id: 1, name: "Round Oak", address: "Tollhouse Way"));

      expect(success, true);
    });
    test("Update non-existant table data", () async {
      final success = await SmartDatabase.updateData<Fridge>(
          Fridge(id: 5, name: "The Mount", address: "Ounsdale Road"));

      expect(success, false);
    });
  });
}
