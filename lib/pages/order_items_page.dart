import "dart:convert" show jsonEncode;

import "package:flutter/material.dart";
import "package:flutter/services.dart";

import "package:smart_fridge/theme.dart";
import "package:smart_fridge/custom_widgets/loader.dart";
import "package:smart_fridge/custom_widgets/number_range_formatter.dart";
import "package:smart_fridge/notifications/in_app_notification.dart";
import "package:smart_fridge/storage/cache_storage.dart";
import "package:smart_fridge/database/db_where_stmt.dart";
import "package:smart_fridge/database/smart_database.dart";
import "package:smart_fridge/models/fridge_item.dart";
import "package:smart_fridge/models/fridge_alert.dart";
import "package:smart_fridge/models/order.dart";
import "package:smart_fridge/models/order_item.dart";

class _OrderItemWithAlert {
  _OrderItemWithAlert(this.item, this.alert, this.alertId);

  final OrderItem item;
  AlertStatus? alert;

  int? alertId;
}

class OrderItemsPage extends StatefulWidget {
  const OrderItemsPage({super.key});

  @override
  State<OrderItemsPage> createState() => _OrderItemsPageState();
}

class _OrderItemsPageState extends State<OrderItemsPage> {
  List<_OrderItemWithAlert> orderItems = [];
  bool isLoading = false;

  final updateInterval = const Duration(seconds: 10);

  @override
  void initState() {
    super.initState();
    _getItems(withLoading: true);
  }

  Future<void> _getItems({bool withLoading = false}) async {
    try {
      if (withLoading) setState(() => isLoading = true);

      // Get items that are not yet expired only
      final items = await SmartDatabase.getData<FridgeItem>({
        // FridgeItem.fridgeId
        "FridgeId": DbWhereStmt(
          condition: DatabaseWhereConditionEnum.and,
          action: DatabaseWhereActionEnum.equals,
          target: CacheStorage.fridgeId,
        ),
      });

      // Get only active or in-progress alerts
      final alerts = await SmartDatabase.getData<FridgeAlert>({
        // FridgeAlert.fridgeId
        "FridgeId": DbWhereStmt(
          condition: DatabaseWhereConditionEnum.and,
          action: DatabaseWhereActionEnum.equals,
          target: CacheStorage.fridgeId,
        ),
        // FridgeAlert.status
        "Status": DbWhereStmt(
          condition: DatabaseWhereConditionEnum.and,
          action: DatabaseWhereActionEnum.notEquals,
          target: AlertStatus.fulfilled.toString(),
        ),
      });

      final List<_OrderItemWithAlert> orderItemsCreated = [];
      final today = DateTime.now();
      Set<String> coveredItems = {};
      for (final item in items) {
        final orderItem = OrderItem(
          originalId: item.id,
          name: item.name,
          amount: 0,
          amountType: item.amountType,
        );

        if (item.name == "Milk") {
          print("HI");
        }

        // Only check alerts for non-expired items
        // Add 1 day, because item is expired at the end of written date
        final checkAlert =
            !item.expiredOn.add(Duration(days: 1)).isBefore(today);
        final alert = checkAlert
            ? alerts.where((a) => a.fridgeItemId == item.id).firstOrNull
            : null;

        final newItem =
            _OrderItemWithAlert(orderItem, alert?.status, alert?.id);
        final itemName = item.name.toLowerCase().trim();
        if (coveredItems.add(itemName)) {
          orderItemsCreated.add(newItem);
        } else if (alert != null) {
          final sameNameOrderItem = orderItemsCreated
              .firstWhere((i) => i.item.name.toLowerCase().trim() == itemName);

          // Use only like `hardest` alert status
          if (sameNameOrderItem.alert == null ||
              alert.status == AlertStatus.active) {
            sameNameOrderItem.alert = alert.status;
            sameNameOrderItem.alertId = alert.id;
          }
        }
      }

      // Show items that are `alerted` at top
      // Sort items by Alert Status first, if same status, then sort by name
      orderItemsCreated.sort((a, b) {
        // Both items has no alerts
        if (a.alert == null && b.alert == null) {
          return a.item.name.toLowerCase().compareTo(b.item.name.toLowerCase());
        }

        // Alert null handles
        if (a.alert == null) return 1;
        if (b.alert == null) return -1;

        // Sort by alert status first
        final statusComparison = a.alert!.index.compareTo(b.alert!.index);
        if (statusComparison != 0) return statusComparison;

        // If same alert status, sort by name
        return a.item.name.toLowerCase().compareTo(b.item.name.toLowerCase());
      });

      setState(() {
        orderItems = orderItemsCreated;
      });
    } catch (e) {
      // In case of error - unset loaded items
      orderItems = [];
    } finally {
      if (withLoading) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Order Items")),
      body: _getBody(context),
    );
  }

  Widget _getBody(BuildContext context) {
    if (isLoading) return Center(child: AppTheme.progressCircle);

    return Column(children: [
      Expanded(
          child: Stack(children: [
        Container(
          constraints: BoxConstraints(maxHeight: 650),
          child: SingleChildScrollView(
            child: Center(
                child: Column(children: [
              if (orderItems.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 100),
                  child: Text("Fridge is empty"),
                )
              else
                for (final orderItem in orderItems) _OrderItemWidget(orderItem),
            ])),
          ),
        ),
        Positioned(
            bottom: 20,
            left: 10,
            child: ElevatedButton(
                onPressed: () async {
                  final orderItemsList = orderItems
                      .map((i) => i.item) // No need `alerts` part here
                      .where((i) => i.amount > 0) // Only take real items
                      .toList();

                  if (orderItemsList.isEmpty) {
                    InAppNotification.showMessage(
                      context,
                      msg: "Order cannot be empty",
                      color: Colors.yellow,
                    );
                    return;
                  }

                  Loader loader = Loader();
                  loader.show(context);
                  try {
                    final itemListStr = jsonEncode(orderItemsList);
                    final newOrder = Order(
                      id: 0,
                      fridgeId: CacheStorage.fridgeId!,
                      itemList: itemListStr,
                      deliveredItemList: "",
                      orderDate: DateTime.now(),
                      deliveredDate: null,
                      driverId: null,
                      status: OrderStatus.created,
                    );

                    final success =
                        await SmartDatabase.insertData(newOrder) != null;

                    // Update alerts to set them as `delivering`
                    final alertIdsToUpdate = orderItems
                        .where((i) => i.item.amount > 0 && i.alertId != null)
                        .map((i) => i.alertId!)
                        .toList();

                    // TODO: bad use of update many
                    for (final alertId in alertIdsToUpdate) {
                      await SmartDatabase.updateSingleAttr<FridgeAlert>(
                          alertId, AlertStatus.delivering.toString(), "Status");
                    }

                    if (context.mounted) {
                      loader.hide(context);
                      InAppNotification.showSuccessOrFailure(
                        context,
                        isSuccess: success,
                        failureMsg: "Unexpected Error during order creation",
                        duration: Duration(seconds: 2),
                      );

                      // Go back to `Orders` Page
                      if (success) Navigator.of(context).pop(true);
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
                    child: Text("Complete Order"),
                  ),
                ]))),
        Positioned(
            bottom: 20,
            right: 10,
            child: ElevatedButton(
                onPressed: () => openItemDialog(context),
                child: Row(children: [
                  Icon(Icons.add_outlined, size: 20, color: Colors.white),
                  Padding(
                    padding: const EdgeInsets.only(left: 5),
                    child: Text("Add Item"),
                  ),
                ])))
      ]))
    ]);
  }

  Future<void> openItemDialog(BuildContext context) async {
    await showDialog<bool?>(
      context: context,
      // Not allow to click outside of the popup to close it
      barrierDismissible: false,
      // Make background just a little darker
      barrierColor: Colors.black.withAlpha(64),
      builder: (context) => _CreateNewOrderItemDialog(addItem: (item) {
        setState(() {
          // Add to the bottom.
          // Note!* for some reason if item added to middle/start of the list, `Amount` does not get retrieved from dialog (but value get saved)
          orderItems.add(item);
        });
      }),
    );
  }
}

class _OrderItemWidget extends StatefulWidget {
  const _OrderItemWidget(this.orderItem);

  final _OrderItemWithAlert orderItem;

  @override
  _OrderItemWidgetState createState() => _OrderItemWidgetState();
}

class _OrderItemWidgetState extends State<_OrderItemWidget> {
  @override
  Widget build(BuildContext context) {
    final alerted = widget.orderItem.alert == AlertStatus.active;
    final alertInDelivery = widget.orderItem.alert == AlertStatus.delivering;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: alertInDelivery
                  ? Colors.yellow
                  : alerted
                      ? Colors.red
                      : Colors.grey.withAlpha(128),
              blurRadius: 2,
              spreadRadius: 1,
            ),
          ],
        ),
        child: ListTile(
          title:
              Text(widget.orderItem.item.name, style: TextStyle(fontSize: 18)),
          minLeadingWidth: 0,
          leading: Container(
            width: 5,
            decoration: BoxDecoration(
              color: alertInDelivery
                  ? Colors.yellow
                  : alerted
                      ? Colors.red
                      : Colors.green.shade200,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min, // Prevent full width
            children: [
              Text(
                "Amount:",
                style: TextStyle(fontSize: 16),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 5, right: 5),
                child: SizedBox(
                  width: 45,
                  height: 40,
                  child: TextFormField(
                    initialValue: widget.orderItem.item.amount.toString(),
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.only(left: 8),
                      counterText: "",
                    ),
                    keyboardType: TextInputType.number,
                    maxLength: 3,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      NumberRangeFormatter(minValue: 0, maxValue: 999)
                    ],
                    onChanged: (value) {
                      final int number = int.tryParse(value) ?? 0;
                      widget.orderItem.item.amount = number;
                    },
                  ),
                ),
              ),
              SizedBox(
                width: 50,
                child: Text(
                  widget.orderItem.item.amountType.toString(),
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CreateNewOrderItemDialog extends StatefulWidget {
  const _CreateNewOrderItemDialog({required this.addItem});

  final void Function(_OrderItemWithAlert item) addItem;

  @override
  _CreateNewOrderItemDialogState createState() =>
      _CreateNewOrderItemDialogState();
}

class _CreateNewOrderItemDialogState extends State<_CreateNewOrderItemDialog> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  AmountType amountType = AmountType.kg;

  Future<void> _onSave(BuildContext context) async {
    final name = nameController.text.trim();
    final amount = amountController.text;

    if (name.isEmpty || amount.isEmpty) {
      InAppNotification.showMessage(context,
          msg: "Please fill all the fields",
          color: Colors.yellowAccent,
          duration: Duration(seconds: 2));
      return;
    }

    final item = OrderItem(
      originalId: 0, // no originalId
      name: name,
      amount: int.parse(amount),
      amountType: amountType,
    );

    // Add item to the list
    widget.addItem(_OrderItemWithAlert(item, null, null));

    // Close popup
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        "New order item",
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: nameController,
            decoration: InputDecoration(labelText: "Name"),
          ),
          SizedBox(height: 20),
          Row(
            children: [
              SizedBox(
                width: 100,
                child: TextField(
                  controller: amountController,
                  decoration: InputDecoration(
                    labelText: "Amount",
                    counterText: "",
                  ),
                  keyboardType: TextInputType.number,
                  maxLength: 3,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    NumberRangeFormatter(minValue: 0, maxValue: 999)
                  ],
                ),
              ),
              SizedBox(width: 20),
              DropdownMenu<AmountType>(
                menuStyle: MenuStyle(
                  padding: WidgetStateProperty.fromMap(
                      {WidgetState.any: EdgeInsets.zero}),
                  side: WidgetStateProperty.fromMap(
                    {WidgetState.any: BorderSide(color: Colors.green.shade900)},
                  ),
                ),
                initialSelection: amountType,
                onSelected: (newValue) {
                  setState(() {
                    if (newValue != null) amountType = newValue;
                  });
                },
                dropdownMenuEntries: AmountType.values
                    .map(
                      (option) => DropdownMenuEntry<AmountType>(
                        value: option,
                        label: option.toString(),
                        style: ButtonStyle(
                          shape: WidgetStateProperty.fromMap({
                            WidgetState.any: RoundedRectangleBorder(
                              side: BorderSide(
                                  color: Colors.green.shade900, width: 0.5),
                            ),
                          }),
                          backgroundColor: WidgetStateProperty.fromMap({
                            WidgetState.focused: Colors.green.shade200,
                            WidgetState.any: Colors.green.shade100,
                          }),
                          padding: WidgetStateProperty.fromMap(
                              {WidgetState.any: EdgeInsets.only(left: 10)}),
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ],
      ),
      actions: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            ElevatedButton(
              onPressed: Navigator.of(context).pop,
              style: AppTheme.buttonStyle["secondary"],
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () => _onSave(context),
              child: Text("Save"),
            ),
          ],
        ),
      ],
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    amountController.dispose();
    super.dispose();
  }
}
