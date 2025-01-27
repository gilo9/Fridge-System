import "package:flutter/material.dart";
import "package:smart_fridge/database/smart_database.dart";

class HealthSafetyPage extends StatefulWidget {
  const HealthSafetyPage({super.key});

  @override
  State<HealthSafetyPage> createState() => _HealthSafetyPageState();
}

class _HealthSafetyPageState extends State<HealthSafetyPage> {
  String _result = "";
  void _reportGenerator(DateTime date) async {
    String dateStr = date.toString();
    dateStr= dateStr.substring(0,10);
    final result = await SmartDatabase.getData(table: "Expired", data: "name,expiration,removal,amount", where: "WHERE expiration > '$dateStr'");
    if (context.mounted) {
      setState(() {
        _result = result;

      });
      print(result);
    }
  }

  DateTime chosenDate = DateTime.now();

  Future<void> _chooseDate(BuildContext context) async {
    final DateTime? chosen = await showDatePicker(
        context: context,
        initialDate: chosenDate,
        firstDate: DateTime(2015, 1),
        lastDate: DateTime(2101));
    if (chosen != null && chosenDate != chosen) {
      setState(() {
        chosenDate = chosen;
      });
      _reportGenerator(chosenDate);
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
                _chooseDate(context);

              },
              child: Text("Select Start Date"),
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
