import "package:intl/intl.dart";
import "package:flutter/material.dart";
import "package:smart_fridge/database/smart_database.dart";
import "package:smart_fridge/models/current_order.dart";
import "package:smart_fridge/models/fridge_item.dart";
import "package:smart_fridge/notifications/in_app_notification.dart";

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
    _getFridgeItems();
    _getCurrentItems(true);
  }

  void _getFridgeItems() async {
    try {
      setState(() => isLoading = true);

      final items = await SmartDatabase.getData<FridgeItem>();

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
      if(loadcheck == true){
        setState(() => isLoading = true);
      }

      final items = await SmartDatabase.getData<CurrentOrder>();

      setState(() => addedItems = items);

      for (int i = 0; i<orderableItems.length; i++){
        for (int j = 0; j< addedItems.length; j++){
          if (orderableItems[i].name == addedItems[j].item){
            orderableItems[i].amount = addedItems[j].amount;
            break;
          }
          else{
            orderableItems[i].amount = 0;
          }
        }
      }
    } catch (e) {
      // In case of error - unset loaded items
      addedItems = [];
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _updateDb(BuildContext context, CurrentOrder item) async {
    final isSuccess = await SmartDatabase.updateSingleAttr<CurrentOrder>(
        item.id, item.amount, "Amount");

    if (isSuccess && context.mounted) {
      _getCurrentItems(false);
      InAppNotification.showMessage(context, msg: "Success");
    }
  }

  Future<void> _increaseItemAmount(String itema, {int amount = 1}) async {
    // TODO: any maximum limits?
    bool found = false;
    for(int i = 0;i < addedItems.length;i++){
      if (addedItems[i].item == itema){
        found = true;
        setState(() => addedItems[i].amount += amount);
        await _updateDb(context, addedItems[i]);
        break;
      }
    }
    if (found == false){
      final newFridgeItem = CurrentOrder(
        id: 0,
        item: itema,
        amount: amount,
      );

      final result = await SmartDatabase.insertData(newFridgeItem);
      _getCurrentItems(false);
    }

  }

  Future<void> _decreaseItemAmount(FridgeItem item, {int amount = 1}) async {
    if (item.amount <= 0) {
      InAppNotification.showMessage(context,
          color: Colors.yellowAccent, msg: "Amount is already at minimum (0)");
      return;
    }

    for (int i = 0; i < addedItems.length; i++){
      if (addedItems[i].item == item.name){
        setState(() => addedItems[i].amount -= amount);
        await _updateDb(context, addedItems[i]);
        break;
      }
    }
    _getCurrentItems(false);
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
            if (orderableItems.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 100),
                child: Text("Fridge is empty :("),
              )
            else
              for (final fridgeItem in orderableItems)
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
    super.dispose();
  }
}
