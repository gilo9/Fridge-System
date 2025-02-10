import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:smart_fridge/models/order_item.dart";

import "package:smart_fridge/theme.dart";
import "package:smart_fridge/custom_widgets/number_range_formatter.dart";

class DeliveryItemsPage extends StatefulWidget {
  const DeliveryItemsPage({super.key});

  @override
  State<DeliveryItemsPage> createState() => _DeliveryItemsPageState();
}

class _DeliveryItemsPageState extends State<DeliveryItemsPage> {
  List<OrderItem> orderItems = [];
  bool isLoading = false;

  final updateInterval = const Duration(seconds: 10);

  @override
  void initState() {
    super.initState();
    // _getItems(withLoading: true);
  }

  // Future<void> _getItems({bool withLoading = false}) async {
  //   try {
  //     if (withLoading) setState(() => isLoading = true);

  //     // Get items that are not yet expired only
  //     final items = await SmartDatabase.getData<FridgeItem>({
  //       // FridgeItem.fridgeId
  //       "FridgeId": DbWhereStmt(
  //         condition: DatabaseWhereConditionEnum.and,
  //         action: DatabaseWhereActionEnum.equals,
  //         target: InAppStorage.fridgeId,
  //       ),
  //     });

  //     // Get only active or in-progress alerts
  //     final alerts = await SmartDatabase.getData<FridgeAlert>({
  //       // FridgeAlert.fridgeId
  //       "FridgeId": DbWhereStmt(
  //         condition: DatabaseWhereConditionEnum.and,
  //         action: DatabaseWhereActionEnum.equals,
  //         target: InAppStorage.fridgeId,
  //       ),
  //       // FridgeAlert.status
  //       "Status": DbWhereStmt(
  //         condition: DatabaseWhereConditionEnum.and,
  //         action: DatabaseWhereActionEnum.notEquals,
  //         target: AlertStatus.fulfilled.toString(),
  //       ),
  //     });

  //     final List<_OrderItemWithAlert> orderItemsCreated = [];
  //     Set<String> coveredItems = {};
  //     for (final fridgeItem in items) {
  //       final item = OrderItem(
  //         name: fridgeItem.name,
  //         amount: 0,
  //         amountType: fridgeItem.amountType,
  //       );

  //       final alert = alerts
  //           .where((a) => a.fridgeItemId == fridgeItem.id)
  //           .firstOrNull
  //           ?.status;

  //       final newItem = _OrderItemWithAlert(item, alert);
  //       final itemName = fridgeItem.name.toLowerCase().trim();
  //       if (coveredItems.add(itemName)) {
  //         orderItemsCreated.add(newItem);
  //       } else if (alert != null) {
  //         final sameNameOrderItem = orderItemsCreated
  //             .firstWhere((i) => i.item.name.toLowerCase().trim() == itemName);

  //         // Use only like `hardest` alert status
  //         if (sameNameOrderItem.alert == null || alert == AlertStatus.active) {
  //           sameNameOrderItem.alert = alert;
  //         }
  //       }
  //     }

  //     setState(() {
  //       // Sort items by name
  //       // No need lowername as we get only unique fridge items
  //       orderItems = orderItemsCreated
  //         ..sort((a, b) => a.item.name.compareTo(b.item.name));
  //     });
  //   } catch (e) {
  //     // In case of error - unset loaded items
  //     orderItems = [];
  //   } finally {
  //     if (withLoading) setState(() => isLoading = false);
  //   }
  // }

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
        SingleChildScrollView(
            child: Center(
                child: Column(children: [
          if (orderItems.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 100),
              child: Text("Fridge is empty"),
            )
          else
            for (final orderItem in orderItems)
              _DeliveryOrderItemWidget(orderItem),
        ]))),
        Positioned(
            bottom: 20,
            left: 10,
            child: ElevatedButton(
                onPressed: () {
                  // final itemListStr = jsonEncode(orderItemsList);

                  // final newOrder = Order(
                  //   id: 0,
                  //   fridgeId: InAppStorage.fridgeId!,
                  //   itemList: itemListStr,
                  //   orderDate: DateTime.now(),
                  //   deliveredDate: null,
                  //   driverId: null,
                  //   status: OrderStatus.created,
                  // );

                  // final success =
                  //     await SmartDatabase.insertData(newOrder) != null;

                  // if (context.mounted) {
                  //   InAppNotification.showSuccessOrFailure(
                  //     context,
                  //     isSuccess: success,
                  //     failureMsg: "Unexpected Error during order creation",
                  //     duration: Duration(seconds: 2),
                  //   );

                  //   // Go back to `Orders` Page
                  //   if (success) Navigator.of(context).pop(true);
                  // }
                },
                child: Row(children: [
                  Icon(Icons.done, size: 20, color: Colors.white),
                  Padding(
                    padding: const EdgeInsets.only(left: 5),
                    child: Text("Complete Order"),
                  ),
                ])))
      ]))
    ]);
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
        child: ListTile(
          title: Text(widget.orderItem.name, style: TextStyle(fontSize: 18)),
          minLeadingWidth: 0,
          leading: Container(
            width: 5,
            decoration: BoxDecoration(
              color: Colors.green.shade200,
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
                    initialValue: widget.orderItem.amount.toString(),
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
                      widget.orderItem.amount = number;
                    },
                  ),
                ),
              ),
              SizedBox(
                width: 50,
                child: Text(
                  widget.orderItem.amountType.toString(),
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
