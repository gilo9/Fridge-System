import "dart:convert";

import "package:flutter/material.dart";
import "package:crypto/crypto.dart";
import "package:smart_fridge/database/smart_database.dart";
import "package:smart_fridge/notifications/in_app_notification.dart";

class HealthSafetyPage extends StatefulWidget {
  const HealthSafetyPage({super.key});

  @override
  State<HealthSafetyPage> createState() => _HealthSafetyPageState();
}

class _HealthSafetyPageState extends State<HealthSafetyPage> {
  String _token = "";
  String _result = "";
  void _reportGenerator() async {
    final result = await SmartDatabase.getData();
    if (result.isNotEmpty && context.mounted) {
      setState(() {
        _result = result;
      });
    }
  }

  _jwtCreator(final String userId, final DateTime expiryDate) {
    final jwt = {"userId": userId, "expiresAt": expiryDate.toIso8601String()};

    final jwtJson = jsonEncode(jwt.toString());
    final jwtBytes = utf8.encode(jwtJson);

    final hash = sha256.convert(jwtBytes);
    return hash.toString();
  }

  String inputText = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.cyan,
        title: Text("Health and Safety"),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: <Widget>[
            ElevatedButton(
              onPressed: () async {
                _reportGenerator();
              },
              child: Text("Get Health and Safety Data"),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 50, right: 50),
            ),
            Container(
                width: 300,
                decoration: BoxDecoration(border: Border.all()),
                child: Text(overflow: TextOverflow.clip, textAlign: TextAlign.left ,_result))
          ],
        ),
      ),
    );
  }
}
