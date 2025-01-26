import "package:flutter/material.dart";
import "package:smart_fridge/database/smart_database.dart";

class HealthSafetyPage extends StatefulWidget {
  const HealthSafetyPage({super.key});

  @override
  State<HealthSafetyPage> createState() => _HealthSafetyPageState();
}

class _HealthSafetyPageState extends State<HealthSafetyPage> {
  String _result = "";
  void _reportGenerator() async {
    final result = await SmartDatabase.getData(table: "Expired", data: "name,expiration,removal,amount");
    if (result.isNotEmpty && context.mounted) {
      setState(() {
        _result = result;
      });
    }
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
