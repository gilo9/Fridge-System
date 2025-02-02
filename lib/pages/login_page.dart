import "package:flutter/material.dart";
import "package:smart_fridge/database/smart_database.dart";
import "package:smart_fridge/models/fridge_item.dart";
import "package:smart_fridge/models/current_order.dart";
import "package:smart_fridge/notifications/in_app_notification.dart";
import "package:smart_fridge/routes.dart";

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
                InAppNotification.showMessage(context, msg: "Success");
                Navigator.of(context).pushNamed(Routes.qr);
              },
              child: Text("Login"),
            ),
            // TODO: Remove after test passed
            ElevatedButton(
              onPressed: () {
                InAppNotification.showMessage(context, msg: "Success");
                Navigator.of(context).pushNamed(Routes.health);
              },
              child: Text("Health and Safety"),
            ),
            ElevatedButton(
              onPressed: () {
                InAppNotification.showMessage(context, msg: "Success");
                Navigator.of(context).pushNamed(Routes.orders);
              },
              child: Text("Orders"),
            ),

            ElevatedButton(
              onPressed: () {
                InAppNotification.showMessage(context, msg: "Success");
                Navigator.of(context).pushNamed(Routes.fridgePage);
              },
              child: Text("Fridge Items"),
            ),
            SizedBox(height: 50),
            ElevatedButton(
              onPressed: () async {
                InAppNotification.showMessage(context,
                    msg: "Test DB Create Tables",
                    color: Colors.lightBlueAccent);
                final result = await SmartDatabase.createTable();

                if (result && context.mounted) {
                  InAppNotification.showMessage(context, msg: "Success");
                }
              },
              child: Text("Test DB Create Tables"),
            ),
            ElevatedButton(
              onPressed: () async {
                InAppNotification.showMessage(context,
                    msg: "Test DB Insert Data", color: Colors.lightBlueAccent);
                // final newFridgeItem = CurrentOrder(
                //   id: 0,
                //   item: "Steak",
                //   amount: 10,
                // );

                final now = DateTime.now();
                final newFridgeItem = FridgeItem(
                  id: 0,
                  name: "Steak",
                  expiration: now.add(Duration(days: 3)),
                  inserted: now,
                  amount: 10,
                );

                final result = await SmartDatabase.insertData(newFridgeItem);

                if (result && context.mounted) {
                  InAppNotification.showMessage(context, msg: "Success");
                }
              },
              child: Text("Test DB Insert Data"),
            ),
            ElevatedButton(
              onPressed: () async {
                InAppNotification.showMessage(context,
                    msg: "Test DB Get Data", color: Colors.lightBlueAccent);
                final items = await SmartDatabase.getData<FridgeItem>();

                if (items.isNotEmpty && context.mounted) {
                  InAppNotification.showMessage(context,
                      msg: items.map((f) => f.name).join(", "));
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
