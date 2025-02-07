import "package:flutter/material.dart";
import "package:smart_fridge/database/db_where_stmt.dart";

import "package:smart_fridge/database/smart_database.dart";
import "package:smart_fridge/models/fridge_item.dart";
import "package:smart_fridge/notifications/in_app_notification.dart";
import "package:smart_fridge/routes.dart";
import "package:smart_fridge/storage/in_app_storage.dart";

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.cyan,
        title: Text("Login"),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          children: [
            ShaderMask(
                shaderCallback: (s) => LinearGradient(
                        colors: [Colors.indigo.shade900, Colors.cyan.shade100])
                    .createShader(Rect.fromLTWH(0, 0, s.width, s.height)),
                child: Icon(Icons.food_bank_outlined,
                    size: 128, color: Colors.blueGrey)),
            SizedBox(height: 100),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pushNamed(Routes.dashboard);
              },
              child: Text("Delivery Driver Page"),
            ),
            // TODO: Remove after test passed
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pushNamed(Routes.health);
              },
              child: Text("Health and Safety"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pushNamed(Routes.orders);
              },
              child: Text("Orders"),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pushNamed(Routes.fridgeItemsPage);
              },
              child: Text("Fridge Items"),
            ),
            SizedBox(height: 50),
            ElevatedButton(
              onPressed: () async {
                InAppNotification.showMessage(
                  context,
                  msg: "Test DB Create Tables",
                  color: Colors.lightBlueAccent,
                );
                final success = await SmartDatabase.createTable();

                if (context.mounted) {
                  InAppNotification.showSuccessOrFailure(context,
                      isSuccess: success);
                }
              },
              child: Text("Test DB Create Tables"),
            ),
            ElevatedButton(
              onPressed: () async {
                InAppNotification.showMessage(context,
                    msg: "Test DB Insert Data", color: Colors.lightBlueAccent);
                // final newItem = Fridge(
                //   id: 1,
                //   name: "Test Fridge"
                // );

                final now = DateTime.now();
                final newItem = FridgeItem(
                  id: 0,
                  fridgeId: InAppStorage.fridgeId,
                  name: "Steak",
                  expiredOn: now.add(Duration(days: 3)),
                  insertedOn: now,
                  amount: 10,
                  alertAmount: 4,
                  amountType: AmountTypeEnum.kg,
                );

                final success = await SmartDatabase.insertData(newItem);
                if (context.mounted) {
                  InAppNotification.showSuccessOrFailure(context,
                      isSuccess: success);
                }
              },
              child: Text("Test DB Insert Data"),
            ),
            ElevatedButton(
              onPressed: () async {
                InAppNotification.showMessage(context,
                    msg: "Test DB Get Data", color: Colors.lightBlueAccent);
                final items = await SmartDatabase.getData<FridgeItem>({
                  // FridgeItem.fridgeId
                  "FridgeId": DbWhereStmt(
                    condition: DatabaseWhereConditionEnum.and,
                    action: DatabaseWhereActionEnum.equals,
                    target: InAppStorage.fridgeId,
                  ),
                });

                if (context.mounted) {
                  InAppNotification.showSuccessOrFailure(
                    context,
                    isSuccess: items.isNotEmpty,
                    successMsg: items.map((f) => f.name).join(", "),
                    failureMsg: "No Items retrieved",
                  );
                }
              },
              child: Text("Test DB Get Data"),
            ),
          ],
        ),
      ),
    );
  }
}
