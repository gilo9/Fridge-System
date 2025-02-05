import "dart:io";

import "package:flutter/material.dart";
import "package:smart_fridge/database/db_where_stmt.dart";

import "package:smart_fridge/database/smart_database.dart";
import "package:smart_fridge/models/current_order.dart";
import "package:smart_fridge/models/fridge_item.dart";
import "package:smart_fridge/notifications/in_app_notification.dart";
import "package:smart_fridge/storage/in_app_storage.dart";

class ItemsorderPage extends StatefulWidget {
  const ItemsorderPage({super.key});

  @override
  State<ItemsorderPage> createState() => _ItemsOrderPageState();
}

class _ItemsOrderPageState extends State<ItemsorderPage> {
  List<FridgeItem> orderableItems = [];
  List<CurrentOrder> addedItems = [];
  bool isLoading = false;

  final updateInterval = const Duration(seconds: 10);

  @override
  void initState() {
    super.initState();
    _getFridgeItems().then((_) => _getCurrentItems(true));
  }

  Future<void> _getFridgeItems() async {
    try {
      setState(() => isLoading = true);
      final items = await SmartDatabase.getData<FridgeItem>({
        // Order.fridgeId
        "FridgeId": DbWhereStmt(
          condition: DatabaseWhereConditionEnum.and,
          action: DatabaseWhereActionEnum.equals,
          target: InAppStorage.fridgeId,
        ),
      });
      setState(() => orderableItems = items);
    } catch (e) {
      // In case of error - unset loaded items
      orderableItems = [];
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _getCurrentItems(bool loadcheck) async {
    try {
      List<CurrentOrder> items = [];
      if (loadcheck == true) {
        setState(() => isLoading = true);
      }
      final File file = File("/storage/emulated/0/Documents/CurrentOrder.txt");
      List<String> fileLines = [];
      if (file.exists() == false) {
        fileLines = [];
      } else {
        fileLines = await file.readAsLines();
      }
      addedItems = [];
      for (int i = 0; i < fileLines.length; i++) {
        List<String> lineSplit = fileLines[i].split(":");
        List<String> itemName = lineSplit[1].split(",");
        CurrentOrder orderSave = CurrentOrder(
          id: 0,
          fridgeId: InAppStorage.fridgeId,
          item: itemName[0].replaceAll(" ", ""),
          amount: int.parse(lineSplit[2]),
        );
        items.add(orderSave);
      }

      setState(() => addedItems = items);

      for (int i = 0; i < orderableItems.length; i++) {
        print(i);
        for (int j = 0; j < addedItems.length; j++) {
          print("${orderableItems[i].amount} = ${addedItems[j].amount}");
          if (orderableItems[i].name == addedItems[j].item) {
            setState(() => orderableItems[i].amount = addedItems[j].amount);
            break;
          } else {
            setState(() => orderableItems[i].amount = 0);
          }
        }
        if (addedItems.isEmpty) {
          setState(() => orderableItems[i].amount = 0);
        }
      }
    } catch (e) {
      // In case of error - unset loaded items
      addedItems = [];
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _increaseItemAmount(String itema, {int amount = 1}) async {
    bool found = false;
    print(addedItems);
    for (int i = 0; i < addedItems.length; i++) {
      print("${addedItems[i].item} = $itema");
      if (addedItems[i].item == itema) {
        found = true;
        setState(() => addedItems[i].amount += amount);
        saveOrder();
        _getCurrentItems(false);
        break;
      }
    }
    if (found == false) {
      final newOrderItem = CurrentOrder(
        id: 0,
        fridgeId: InAppStorage.fridgeId,
        item: itema,
        amount: amount,
      );

      // TODO: error handling
      addedItems.add(newOrderItem);
      print(addedItems);
      saveOrder();
      _getCurrentItems(false);
    }
  }

  Future<void> _decreaseItemAmount(FridgeItem item, {int amount = 1}) async {
    if (item.amount <= 0) {
      InAppNotification.showMessage(context,
          color: Colors.yellowAccent, msg: "Amount is already at minimum (0)");
      return;
    }

    for (int i = 0; i < addedItems.length; i++) {
      if (addedItems[i].item == item.name) {
        setState(() => addedItems[i].amount -= amount);
        saveOrder();
        _getCurrentItems(false);
        break;
      }
    }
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
                onPressed: () => _increaseItemAmount(fridgeItem.name),
                icon: Icon(Icons.add_circle_outline_rounded,
                    color: Colors.cyan.shade800, size: 32),
              ),
              IconButton(
                onPressed: () => _decreaseItemAmount(fridgeItem),
                icon: Icon(Icons.remove_circle_outline_rounded,
                    color: Colors.cyan.shade800, size: 32),
              )
            ],
          ),
        ),
      ),
    );
  }

  void saveOrder() async {
    final File file = File("/storage/emulated/0/Documents/CurrentOrder.txt");
    file.writeAsString("");

    for (int i = 0; i < addedItems.length; i++) {
      await file.writeAsString(
          "Item Name: ${addedItems[i].item},   Amount: ${addedItems[i].amount}\n",
          mode: FileMode.append);
    }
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
                        msg: "TO BE IMPLEMENTED!",
                        color: Colors.lightBlueAccent);
                  },
                  child: Text("Add New Item")),
            ),
            if (orderableItems.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 100),
                child: Text("Fridge is empty :("),
              )
            else
              for (final fridgeItem in orderableItems)
                _getFridgeItemCard(fridgeItem),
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
    super.dispose();
  }
}
