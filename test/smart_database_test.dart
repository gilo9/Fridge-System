// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.


import "dart:convert";

import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:smart_fridge/database/db_configs.dart";
import "package:smart_fridge/database/db_where_stmt.dart";
import "package:smart_fridge/database/smart_database.dart";
import 'package:collection/collection.dart';

import "package:smart_fridge/application.dart";
import "package:smart_fridge/models/current_order.dart";
import "package:smart_fridge/models/expired_fridge_item.dart";
import "package:smart_fridge/models/fridge.dart";
import "package:smart_fridge/models/fridge_item.dart";
import "package:smart_fridge/models/order.dart";
import "package:smart_fridge/models/user.dart";
import "package:smart_fridge/storage/in_app_storage.dart";

void main() {
  SmartDatabase.configs = DbConfigs(databaseIp: "192.168.0.25");
  test("Create Table", () async{
    final success = await SmartDatabase.createTable();

    expect(success, false);
  });
  group('Add to Table',()
  {
    test("Add to Fridge Table", () async{
      final now = DateTime.now();
      final newFridge = Fridge(
        id: 0,
        name: "Round Oak",

      );
      final success = await SmartDatabase.insertData(newFridge);

      expect(success, true);
    });
    test("Add to Users Table", () async{
      final newUser = User(
        id: 0,
        fridgeId: InAppStorage.fridgeId,
        name: "Mike",
      );
      final success = await SmartDatabase.insertData(newUser);

      expect(success, true);
    });
    test("Add to Item Table", () async {
      final now = DateTime.now();
      final newItem = FridgeItem(
        id: 0,
        fridgeId: InAppStorage.fridgeId,
        name: "Steak",
        expiredOn: now.add(Duration(days: 3)),
        insertedOn: now,
        amount: 10,
        isLitres: false,
      );
      final success = await SmartDatabase.insertData(newItem);

      expect(success, true);
    });
    test("Add to Expired Table", () async{
      final now = DateTime.now();
      final expiredItem = ExpiredFridgeItem(
        id: 0,
        fridgeId: InAppStorage.fridgeId,
        name: "Steak",
        expiredOn: now.subtract(Duration(days: 3)),
        removal: now,
        amount: 10,
      );
      final success = await SmartDatabase.insertData(expiredItem);

      expect(success, true);
    });
    test("Add to Orders Table", () async{
      final now = DateTime.now();
      final newOrder = Order(
        id: 0,
        fridgeId: InAppStorage.fridgeId,
        itemList: "Steak.10,Potatoes.40,ChickenBreast.20,Carrots.30",
        orderDate: now,
      );
      final success = await SmartDatabase.insertData(newOrder);

      expect(success, true);
    });
    test("Add to CurrentOrders Table", () async{
      final newCurrent = CurrentOrder(
        id: 0,
        fridgeId: InAppStorage.fridgeId,
        item: "Steak",
        amount: 10,
      );
      final success = await SmartDatabase.insertData(newCurrent);

      expect(success, true);
    });


  });
  group('Get Function',() {
    test("Get from Table", () async {
      List<Fridge> fridgeCheck = [Fridge(id: 1, name: "The Mount")];

      // Get all items with id > 0
      List<Fridge> items = await SmartDatabase.getData<Fridge>({
        // Fridge.id
        "Id": DbWhereStmt(
          condition: DatabaseWhereConditionEnum.and,
          action: DatabaseWhereActionEnum.more,
          target: 0,
        ),
      });

      expect: () => (fridgeCheck == items);

    });
    test("No Where Clause", () async {
      List<Fridge> fridgeCheck = [Fridge(id: 1, name: "The Mount")];

      // Get all items with id > 0
      List<Fridge> items = await SmartDatabase.getData<Fridge>({
      });

      expect(items.isEmpty, true);
    });
    test("Get Nothing from Table", () async {
      List<Fridge> fridgeCheck = [Fridge(id: 1, name: "The Mount")];

      // Get all items with id > 0
      List<Fridge> items = await SmartDatabase.getData<Fridge>({
        // Fridge.id
        "Id": DbWhereStmt(
          condition: DatabaseWhereConditionEnum.and,
          action: DatabaseWhereActionEnum.more,
          target: 10,
        ),
      });

      expect(items.isEmpty, true);
    });
  });
  group('Delete Table Data',()
  {
    test("Delete all table data", () async {
      final success = await SmartDatabase.deleteAllTableData<FridgeItem>();

      expect(success, true);
    });
    test("Delete foreign key table data", () async {
      final success = await SmartDatabase.deleteAllTableData<Fridge>();

      expect(success, false);
    });
  });
  group('Update Table Data',()
  {
    test("Update table data", () async {
      final success = await SmartDatabase.updateData<Fridge>(Fridge(id: 1, name: "Round Oak"));

      expect(success, true);
    });
    test("Update non-existant table data", () async {
      final success = await SmartDatabase.updateData<Fridge>(Fridge(id: 5, name: "The Mount"));

      expect(success, false);
    });
  });
  group('Update Single Attribute',()
  {
    test("Update single Name", () async {
      final success = await SmartDatabase.updateSingleAttr<Fridge>(1, "The Mount", "Name");

      expect(success, true);
    });
    test("Update non-existent single Name", () async {
      final success = await SmartDatabase.updateSingleAttr<Fridge>(4, "The Mount", "Name");

      expect(success, false);
    });
  });
}
