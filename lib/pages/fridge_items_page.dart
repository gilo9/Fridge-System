import "dart:async" show Timer;

import "package:intl/intl.dart";
import "package:flutter/material.dart";

import "package:smart_fridge/database/smart_database.dart";
import "package:smart_fridge/models/fridge_item.dart";
import "package:smart_fridge/notifications/in_app_notification.dart";

class FridgeItemsPage extends StatefulWidget {
  const FridgeItemsPage({super.key});

  @override
  State<FridgeItemsPage> createState() => _FridgeItemsPageState();
}

class _FridgeItemsPageState extends State<FridgeItemsPage> {
  List<FridgeItem> fridgeItems = [];
  bool isLoading = false;

  Timer? _timer;
  final updateInterval = const Duration(seconds: 10);

  @override
  void initState() {
    super.initState();
    _getItems();
    _timer = Timer.periodic(updateInterval, (timer) => _getItems());
  }

  void _getItems() async {
    try {
      setState(() => isLoading = true);

      final todayDateStr = DateFormat("yyyy-MM-dd").format(DateTime.now());
      final items = await SmartDatabase.getData<FridgeItem>(
        where: DatabaseWhereCondition(
          param: "Expiration", // FridgeItem.expiration
          whereAction: DatabaseWhereEnum.moreOrEqual,
          target: todayDateStr,
          isTargetAString: true,
        ),
      );

      setState(() => fridgeItems = items);
    } catch (e) {
      // In case of error - unset loaded items
      fridgeItems = [];
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _updateDb(BuildContext context, FridgeItem item) async {
    final isSuccess = await SmartDatabase.updateSingleAttr<FridgeItem>(
        item.id, item.amount, "Amount");

    if (isSuccess && context.mounted) {
      InAppNotification.showMessage(context, msg: "Success");
    }
  }

  Future<void> _increaseItemAmount(FridgeItem item, {int amount = 1}) async {
    // TODO: any maximum limits?

    setState(() => item.amount += amount);
    await _updateDb(context, item);
  }

  Future<void> _decreaseItemAmount(FridgeItem item, {int amount = 1}) async {
    if (item.amount <= 0) {
      InAppNotification.showMessage(context,
          color: Colors.yellowAccent, msg: "Amount is already at minimum (0)");
      return;
    }

    setState(() => item.amount -= amount);
    await _updateDb(context, item);
  }

  Widget _getFridgeItemCard(FridgeItem fridgeItem) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withAlpha(128),
              blurRadius: 5,
              spreadRadius: 2,
            ),
          ],
        ),
        child: ListTile(
          title: Text(fridgeItem.name),
          subtitle: Text("Amount: ${fridgeItem.amount}"),
          trailing: Row(
            mainAxisSize: MainAxisSize.min, // Prevent full width
            children: [
              IconButton(
                onPressed: () => _increaseItemAmount(fridgeItem),
                icon: Icon(Icons.add_circle_outline_rounded,
                    color: Colors.cyan.shade800, size: 32),
              ),
              IconButton(
                onPressed: () => _decreaseItemAmount(fridgeItem),
                icon: Icon(Icons.remove_circle_outline_rounded,
                    color: Colors.cyan.shade800, size: 32),
              ),
              IconButton(
                onPressed: () {},
                icon: Icon(Icons.question_mark_rounded,
                    color: Colors.cyan.shade800, size: 32),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _getBody() {
    if (isLoading) {
      return Center(
        child: const CircularProgressIndicator(
          strokeWidth: 10,
          color: Colors.blueGrey,
          strokeCap: StrokeCap.round,
        ),
      );
    }

    return SingleChildScrollView(
      child: Center(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: ElevatedButton(
                  onPressed: () {
                    InAppNotification.showMessage(context,
                        msg: "TO BE IMPLEMENTED!", color: Colors.blueAccent);
                  },
                  child: Text("Add New Item")),
            ),
            if (fridgeItems.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 100),
                child: Text("Fridge is empty :("),
              )
            else
              for (final fridgeItem in fridgeItems)
                _getFridgeItemCard(fridgeItem)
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
        title: Text("Fridge Items"),
        centerTitle: true,
      ),
      body: _getBody(),
    );
  }

  @override
  void dispose() {
    // Prevent timer being orphaned and related memory leaks
    _timer?.cancel();
    super.dispose();
  }
}
