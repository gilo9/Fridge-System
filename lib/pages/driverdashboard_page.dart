import "dart:math" show Random;
import "dart:convert";

import "package:crypto/crypto.dart";
import "package:flutter/material.dart";
import "package:smart_fridge/notifications/in_app_notification.dart";

class DriverDashboard extends StatefulWidget {
  const DriverDashboard({super.key});

  @override
  State<DriverDashboard> createState() => _DriverDashboardState();
}

class _DriverDashboardState extends State<DriverDashboard> {
  Row _createOrder(String orderNumber) {
    String code = _jwtCreator(orderNumber, DateTime.now());
    Row r = Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Text("Order #$orderNumber"),
        FloatingActionButton(
            onPressed: () {
              InAppNotification.showMessage(
                context,
                msg: "Code is now active for 10 minutes",
                color: Colors.lightBlueAccent,
              );
            },
            tooltip: "Get Code",
            child: Text("Get Code", textAlign: TextAlign.center)),
        Column(
          children: [
            Text(
              "Time remaining : 9:59",
              textAlign: TextAlign.center,
            ),
            Text("Code: $code")
          ],
        ),
      ],
    );
    return r;
  }
  /* void _tokenGenerator() {
    setState(() {
      _token = _jwtCreator(inputText, DateTime.now().add(const Duration(minutes: 10)));
    });
  } */

  String _jwtCreator(final String userId, final DateTime expiryDate) {
    final jwt = {
      "userId": userId,
      "expiresAt": expiryDate.toIso8601String(),
    };

    final jwtJson = jsonEncode(jwt);
    final jwtBytes = utf8.encode(jwtJson);
    final hash = sha256.convert(jwtBytes).toString();

    // Generate a random OTP (6-digit)
    final chunk = Random.secure().nextInt(hash.length);
    final otp = hash.substring(chunk - 4, chunk);

    return otp;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.cyan,
        title: const Text("Dashboard"),
        centerTitle: true,
      ),
      body: Center(
          child: Column(children: [
        Text("Orders"),
        SizedBox(height: 30),
        _createOrder("1"),
        SizedBox(height: 30),
        _createOrder("2"),
        SizedBox(height: 30),
        _createOrder("3"),
      ])),
    );
  }
}
