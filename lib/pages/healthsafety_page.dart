import "package:intl/intl.dart";
import "package:flutter/material.dart";
import "package:smart_fridge/database/db_where_stmt.dart";

import "package:smart_fridge/database/smart_database.dart";
import "package:smart_fridge/helpers/datetime_helper.dart";
import "package:smart_fridge/models/fridge_item.dart";
import "package:smart_fridge/storage/in_app_storage.dart";

class HealthSafetyPage extends StatefulWidget {
  const HealthSafetyPage({super.key});

  @override
  State<HealthSafetyPage> createState() => _HealthSafetyPageState();
}

class _HealthSafetyPageState extends State<HealthSafetyPage> {
  List<FridgeItem> items = [];
  DateTime chosenDate = DateTime.now();

  void _reportGenerator(DateTime date) async {
    final selectedDateStr = DateFormat("yyyy-MM-dd").format(date);

    final items = await SmartDatabase.getData<FridgeItem>({
      // FridgeItem.fridgeId
      "FridgeId": DbWhereStmt(
        condition: DatabaseWhereConditionEnum.and,
        action: DatabaseWhereActionEnum.equals,
        target: InAppStorage.fridgeId,
      ),
      // FridgeItem.expiredOn
      "ExpiredOn": DbWhereStmt(
        condition: DatabaseWhereConditionEnum.and,
        action: DatabaseWhereActionEnum.moreOrEqual,
        target: selectedDateStr,
      ),
    });

    if (context.mounted) {
      setState(() => this.items = items);
      print(items);
    }
  }

  Future<void> _chooseDate(BuildContext context) async {
    final DateTime? chosen = await showDatePicker(
      context: context,
      initialDate: chosenDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );

    if (chosen != null && chosenDate != chosen) {
      setState(() => chosenDate = chosen);
      _reportGenerator(chosenDate);
    }
  }

  Widget _getItemCard(FridgeItem item) {
    return Card(
      color: Colors.white70,
      child: SizedBox(
        width: 250,
        height: 100,
        child: Column(
          children: [
            SizedBox(height: 10),
            Text(item.name),
            Text("Expiring on: ${DatetimeHelper.dateToStr(item.expiredOn)}"),
            Text("Inserted on: ${DatetimeHelper.dateToStr(item.insertedOn)}"),
            Text("Amount : ${item.amount} ${item.amountType}"),
          ],
        ),
      ),
    );
  }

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
              onPressed: () => _chooseDate(context),
              child: Text("Select Start Date"),
            ),
            Padding(padding: const EdgeInsets.only(left: 50, right: 50)),
            SizedBox(
              height: 600,
              child: SingleChildScrollView(
                  child: Column(
                children: [
                  for (final item in items) _getItemCard(item),
                  if (items.isEmpty) Text("No Items")
                ],
              )),
            )
          ],
        ),
      ),
    );
  }
}
