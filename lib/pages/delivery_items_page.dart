import "dart:async" show Timer;
import "dart:convert" show jsonEncode;

import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:smart_fridge/custom_widgets/loader.dart";
import "package:smart_fridge/database/smart_database.dart";

import "package:smart_fridge/custom_widgets/number_range_formatter.dart";
import "package:smart_fridge/helpers/dialog_helper.dart";
import "package:smart_fridge/models/fridge_alert.dart";
import "package:smart_fridge/models/fridge_item.dart";
import "package:smart_fridge/models/order.dart";
import "package:smart_fridge/models/order_item.dart";
import "package:smart_fridge/notifications/in_app_notification.dart";
import "package:smart_fridge/theme.dart";

class OrderWithTokenExpiration {
  const OrderWithTokenExpiration(this.order, this.accessTokenExpired);
  final Order order;
  final DateTime accessTokenExpired;
}

class DeliveryItemsPage extends StatefulWidget {
  const DeliveryItemsPage({super.key});

  @override
  State<DeliveryItemsPage> createState() => _DeliveryItemsPageState();
}

class _DeliveryItemsPageState extends State<DeliveryItemsPage> {
  // Get `Order` and token expired date from route arguments
  late final orderWithTokenExpiration =
      ModalRoute.of(context)?.settings.arguments as OrderWithTokenExpiration;

  late final order = orderWithTokenExpiration.order;
  late final tokenExpiration = orderWithTokenExpiration.accessTokenExpired;
  late final orderItems = OrderItem.fromJsonList(order.itemList);

  int remainingTimeSecs = 0;

  bool inExitDialog = false;
  Timer? _timer;

  void _updateRemainingTime(BuildContext context) {
    if (remainingTimeSecs < 0) return;

    setState(() {
      remainingTimeSecs = tokenExpiration.difference(DateTime.now()).inSeconds;
    });

    if (remainingTimeSecs <= 0) {
      inExitDialog = true;
      // Access Token time expired
      showDialog<bool>(
        context: context,
        // Make background just a little darker
        barrierColor: Colors.black.withAlpha(64),
        builder: (context) => AlertDialog(
          title: Text("Oh no! Your access token just expired!"),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: Navigator.of(context).pop,
                  child: Text("Ok"),
                ),
              ],
            ),
          ],
        ),
      ).then((_) {
        // go back to validation page
        if (context.mounted) {
          Navigator.of(context).pop();
        }
        inExitDialog = false;
      });
    }
  }

  String _getRemainingTimeStr() {
    if (remainingTimeSecs <= 0) return "00:00";

    final mins = remainingTimeSecs ~/ 60;
    final secs = remainingTimeSecs % 60;
    return "${mins.toString().padLeft(2, "0")}:${secs.toString().padLeft(2, "0")}";
  }

  @override
  void initState() {
    super.initState();

    // Update timer every 1 sec
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (!inExitDialog) _updateRemainingTime(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Order Items")),
      body: _getBody(context),
    );
  }

  Widget _getBody(BuildContext context) {
    return Column(children: [
      Expanded(
          child: Stack(children: [
        Container(
          constraints: BoxConstraints(maxHeight: 650),
          child: SingleChildScrollView(
              child: Center(
                  child: Column(children: [
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 10),
              child: Text(
                "Remaining time token valid: ${_getRemainingTimeStr()}",
                style: TextStyle(fontSize: 16),
              ),
            ),
            if (orderItems.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 100),
                child: Text("Fridge is empty"),
              )
            else
              for (final orderItem in orderItems)
                _DeliveryOrderItemWidget(orderItem),
          ]))),
        ),
        Positioned(
            bottom: 20,
            left: 10,
            child: ElevatedButton(
                onPressed: () async {
                  final anyDataNotCompleted = orderItems.any(
                      (i) => i.expiresOn == null && i.amountDelivered != 0);

                  if (anyDataNotCompleted) {
                    InAppNotification.showMessage(context,
                        msg: "Some data is missing", color: Colors.yellow);
                    return;
                  }

                  final anyFoodMissing =
                      orderItems.any((i) => i.amountDelivered == 0);
                  if (anyFoodMissing) {
                    final toContinue = await showDialog<bool>(
                      context: context,
                      // Make background just a little darker
                      barrierColor: Colors.black.withAlpha(64),
                      builder: (context) => AlertDialog(
                        title: Text("Some food is missing!"),
                        content: Text("Are you sure you want to continue?"),
                        actions: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              ElevatedButton(
                                onPressed: () =>
                                    Navigator.of(context).pop(false),
                                style: AppTheme.buttonStyle["secondary"],
                                child: Text("No"),
                              ),
                              ElevatedButton(
                                onPressed: () =>
                                    Navigator.of(context).pop(true),
                                child: Text("Yes"),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );

                    if (toContinue != true) return;
                  }

                  if (!context.mounted) return;

                  Loader loader = Loader();
                  loader.show(context);

                  final today = DateTime.now();
                  try {
                    final deliveredItems = orderItems
                        .where((i) => i.amountDelivered != 0)
                        .toList();

                    // TODO: bad use of insert many as package we are using does not really supports it
                    for (final orderItem in deliveredItems) {
                      final newFridgeItem = FridgeItem(
                        id: 0,
                        fridgeId: order.fridgeId,
                        name: orderItem.name,
                        amount: orderItem.amountDelivered,
                        amountType: orderItem.amountType,
                        expiredOn: orderItem.expiresOn!,
                        insertedOn: today,
                        alertAmount: 0,
                      );

                      await SmartDatabase.insertData(newFridgeItem);

                      // Update Alerts
                      await SmartDatabase.updateSingleAttr<FridgeAlert>(
                        orderItem.originalId,
                        AlertStatus.fulfilled.toString(),
                        "Status",
                        // Update by `FridgeItemId`
                        key: "FridgeItemId",
                      );
                    }

                    final deliveredItemsStr = jsonEncode(deliveredItems);
                    final updatedOrder = Order(
                      id: order.id,
                      fridgeId: order.fridgeId,
                      itemList: order.itemList,
                      deliveredItemList: deliveredItemsStr,
                      orderDate: order.orderDate,
                      deliveredDate: today,
                      driverId: order.driverId,
                      status: OrderStatus.delivered,
                    );

                    await SmartDatabase.updateData(updatedOrder);
                    if (context.mounted) {
                      // Hide Loading
                      loader.hide(context);

                      // Show success message
                      InAppNotification.showMessage(context,
                          msg: "Success", color: Colors.greenAccent);

                      // Go back
                      Navigator.of(context).pop();
                      Navigator.of(context).pop(true);
                    }
                  } catch (e) {
                    if (context.mounted) {
                      loader.hide(context);
                      InAppNotification.showMessage(
                        context,
                        msg: "Unexpected error during items insertion",
                        color: Colors.red,
                        duration: Duration(seconds: 2),
                      );
                    }
                  }
                },
                child: Row(children: [
                  Icon(Icons.done, size: 20, color: Colors.white),
                  Padding(
                    padding: const EdgeInsets.only(left: 5),
                    child: Text("Finish Order"),
                  ),
                ])))
      ]))
    ]);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

class _DeliveryOrderItemWidget extends StatefulWidget {
  const _DeliveryOrderItemWidget(this.orderItem);

  final OrderItem orderItem;

  @override
  _DeliveryOrderItemWidgetState createState() =>
      _DeliveryOrderItemWidgetState();
}

class _DeliveryOrderItemWidgetState extends State<_DeliveryOrderItemWidget> {
  final TextEditingController expiresOnController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withAlpha(128),
              blurRadius: 2,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                  child: Text(widget.orderItem.name,
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold))),
              Text(
                "Expected Amount: ${widget.orderItem.amount}",
                style: TextStyle(fontSize: 16),
              ),
              Row(
                children: [
                  Text(
                    "Delivered Amount:",
                    style: TextStyle(fontSize: 16),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(5),
                    child: SizedBox(
                      width: 45,
                      height: 40,
                      child: TextFormField(
                        initialValue: "0",
                        decoration: InputDecoration(
                          contentPadding: EdgeInsets.only(left: 8),
                          counterText: "",
                        ),
                        keyboardType: TextInputType.number,
                        maxLength: 3,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          NumberRangeFormatter(
                              minValue: 0, maxValue: widget.orderItem.amount)
                        ],
                        onChanged: (value) {
                          final int number = int.tryParse(value) ?? 0;
                          widget.orderItem.amountDelivered = number;
                        },
                      ),
                    ),
                  ),
                  Text(
                    widget.orderItem.amountType.toString(),
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
              Row(
                children: [
                  Text(
                    "Food Expiry Date:",
                    style: TextStyle(fontSize: 16),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 5, top: 5, bottom: 5),
                    child: SizedBox(
                      width: 200,
                      height: 45,
                      child: TextField(
                        controller: expiresOnController,
                        decoration: InputDecoration(
                          labelText: "Expires On",
                          suffixIcon: Icon(Icons.calendar_today_rounded),
                        ),
                        readOnly: true,
                        onTap: () => DialogHelper.selectDate(
                          context,
                          expiresOnController,
                          onSelected: (selectedDate) =>
                              widget.orderItem.expiresOn = selectedDate,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    expiresOnController.dispose();
    super.dispose();
  }
}
