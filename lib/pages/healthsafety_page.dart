import "package:flutter/material.dart";
import "package:smart_fridge/custom_widgets/loader.dart";
import "package:smart_fridge/database/db_convert.dart";

import "package:smart_fridge/database/smart_database.dart";
import "package:smart_fridge/database/db_where_stmt.dart";
import "package:smart_fridge/helpers/dialog_helper.dart";
import "package:smart_fridge/notifications/in_app_notification.dart";
import "package:smart_fridge/storage/in_app_storage.dart";
import "package:smart_fridge/helpers/date_helper.dart";
import "package:smart_fridge/models/fridge_item.dart";

class HealthSafetyPage extends StatefulWidget {
  const HealthSafetyPage({super.key});

  @override
  State<HealthSafetyPage> createState() => _HealthSafetyPageState();
}

class _HealthSafetyPageState extends State<HealthSafetyPage> {
  final today = DateTime.now();
  final minDate = DateTime.now().subtract(Duration(days: 365 * 10));

  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController =
      TextEditingController(text: DateHelper.dateToStr(DateTime.now()));

  bool isLoading = false;
  List<FridgeItem> historyItems = [];

  void _getItems(BuildContext context) async {
    final startDateStr = startDateController.text;
    final endDateStr = endDateController.text;
    if (startDateStr.isEmpty || endDateStr.isEmpty) {
      InAppNotification.showMessage(context,
          msg: "Selected Start & End dates", color: Colors.yellow);
      return;
    }

    final startDate = DateHelper.strToDate(startDateStr);
    final endDate = DateHelper.strToDate(endDateStr);
    if (startDate.isAfter(endDate)) {
      InAppNotification.showMessage(context,
          msg: "Start Date cannot be before End Date", color: Colors.yellow);
      return;
    }

    Loader loader = Loader();
    loader.show(context);
    try {
      // Get only expired non-empty food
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
          action: DatabaseWhereActionEnum.lessOrEqual,
          target: DbConvert.getStrDate(endDate),
        ),
        // FridgeItem.insertedOn
        "InsertedOn": DbWhereStmt(
          condition: DatabaseWhereConditionEnum.and,
          action: DatabaseWhereActionEnum.moreOrEqual,
          target: DbConvert.getStrDate(startDate),
        ),
        // FridgeItem.amount
        "Amount": DbWhereStmt(
          condition: DatabaseWhereConditionEnum.and,
          action: DatabaseWhereActionEnum.more,
          target: 0,
        ),
      });

      setState(() => historyItems = items);
    } catch (e) {
      // In case of error - unset items
      historyItems = [];
    } finally {
      // Finish loading
      if (context.mounted) loader.hide(context);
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
            Text("Expired on: ${DateHelper.dateToStr(item.expiredOn)}"),
            Text("Inserted on: ${DateHelper.dateToStr(item.insertedOn)}"),
            Text("Amount Expired: ${item.amount} ${item.amountType}"),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Health and Safety")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                children: [
                  SizedBox(height: 10),
                  TextField(
                    controller: startDateController,
                    decoration: InputDecoration(
                      labelText: "Start Date",
                      suffixIcon: Icon(Icons.calendar_today_rounded),
                    ),
                    readOnly: true,
                    onTap: () => DialogHelper.selectDate(
                      context,
                      startDateController,
                      minDate: minDate,
                      maxDate: today,
                    ),
                  ),
                  SizedBox(height: 20),
                  TextField(
                    controller: endDateController,
                    decoration: InputDecoration(
                      labelText: "End Date",
                      suffixIcon: Icon(Icons.calendar_today_rounded),
                    ),
                    readOnly: true,
                    onTap: () => DialogHelper.selectDate(
                      context,
                      endDateController,
                      minDate: minDate,
                      maxDate: today,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: ElevatedButton(
                      onPressed: () => _getItems(context),
                      child: Text("Search"),
                    ),
                  ),
                ],
              ),
            ),
            SingleChildScrollView(
                child: Column(
              children: [
                for (final item in historyItems) _getItemCard(item),
                if (historyItems.isEmpty) Text("No Items")
              ],
            ))
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    startDateController.dispose();
    endDateController.dispose();
    super.dispose();
  }
}
