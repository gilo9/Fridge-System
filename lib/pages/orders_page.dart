import "package:flutter/material.dart";

import "package:smart_fridge/database/smart_database.dart";
import "package:smart_fridge/database/db_where_stmt.dart";
import "package:smart_fridge/helpers/file_helper.dart";
import "package:smart_fridge/models/order_item.dart";
import "package:smart_fridge/routes.dart";
import "package:smart_fridge/storage/cache_storage.dart";
import "package:smart_fridge/helpers/date_helper.dart";
import "package:smart_fridge/models/order.dart";
import "package:smart_fridge/theme.dart";

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  List<Order> orders = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _getOrders();
  }

  Future<void> _getOrders() async {
    try {
      setState(() => isLoading = true);
      final dbOrders = await SmartDatabase.getData<Order>({
        // Order.fridgeId
        "FridgeId": DbWhereStmt(
          condition: DatabaseWhereConditionEnum.and,
          action: DatabaseWhereActionEnum.equals,
          target: CacheStorage.fridgeId,
        ),
      });

      // Reverse order to see latest orders first
      setState(() => orders = dbOrders..sort((a, b) => a.id - b.id));
    } catch (e) {
      // In case of error - unset orders
      orders = [];
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Orders and History")),
      body: _getBody(),
    );
  }

  Widget _getBody() {
    if (isLoading) return Center(child: AppTheme.progressCircle);

    return Padding(
      padding: const EdgeInsets.only(left: 10, right: 10),
      child: Column(children: [
        Expanded(
            child: Stack(children: [
          Container(
            constraints: BoxConstraints(maxHeight: 650),
            child: SingleChildScrollView(
                child: Center(
                    child: Column(children: [
              if (orders.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 100),
                  child: Text("No Orders created"),
                )
              else
                for (final order in orders) _getOrderCard(context, order),
            ]))),
          ),
          Positioned(
              bottom: 20,
              right: 20,
              child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context)
                        .pushNamed(Routes.orderItems)
                        .then((value) {
                      // Update page only if order was actually created
                      if (value == true) _getOrders();
                    });
                  },
                  child: Row(children: [
                    Icon(Icons.add_outlined, size: 20, color: Colors.white),
                    Padding(
                      padding: const EdgeInsets.only(left: 5),
                      child: Text("Add New Order"),
                    ),
                  ])))
        ]))
      ]),
    );
  }
}

Widget _getOrderCard(BuildContext context, Order order) {
  final isDelivered = order.status == OrderStatus.delivered;
  final isInDelivery = order.status == OrderStatus.assigned;

  final deliveredDateStr = order.deliveredDate == null
      ? "not yet"
      : DateHelper.dateToStr(order.deliveredDate!);

  final List<OrderItem> orderItems = OrderItem.fromJsonList(order.itemList);
  final List<OrderItem> orderItemsDelivered =
      OrderItem.fromJsonList(order.deliveredItemList);

  final itemBorder = BorderSide(
    color: isDelivered
        ? Colors.greenAccent.withAlpha(128)
        : isInDelivery
            ? Colors.blueAccent.withAlpha(64)
            : Colors.grey.shade300,
    width: isDelivered || isInDelivery ? 4 : 1,
  );

  return Padding(
    padding: const EdgeInsets.only(top: 20),
    child: ExpansionTile(
      collapsedShape: OutlineInputBorder(
        borderSide: itemBorder,
        borderRadius: BorderRadius.circular(10),
      ),
      shape: OutlineInputBorder(
        borderSide: itemBorder,
        borderRadius: BorderRadius.circular(10),
      ),
      backgroundColor: Colors.grey.shade300,
      collapsedBackgroundColor: Colors.grey.shade200,
      showTrailingIcon: false,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Order #${order.id}",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          IconButton(
            onPressed: () {
              // Format info into document style
              final orderItemsListStr = orderItems
                  .map((o) => "${o.name} ${o.amount} ${o.amountType}")
                  .join("\n");
              final orderItemsListDeliveredStr = orderItemsDelivered.isNotEmpty
                  ? orderItemsDelivered
                      .map((o) => "${o.name} ${o.amount} ${o.amountType}")
                      .join("\n")
                  : "No Items Delivered";

              final fileContent =
                  "Order:\n$orderItemsListStr${order.status == OrderStatus.delivered ? "\n\nDelivered:\n$orderItemsListDeliveredStr" : ""}";

              FileHelper.dowloadFile(
                context,
                fileName: "order${order.id}.txt",
                fileContent: fileContent,
              );
            },
            icon: Icon(
              Icons.file_download,
              color: Colors.cyan.shade800,
              size: 32,
            ),
          ),
        ],
      ),
      subtitle: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("Created: ${DateHelper.dateToStr(order.orderDate)}"),
          Text("Delivered: $deliveredDateStr"),
        ],
      ),
      children: [
        Container(
          color: Colors.grey.shade100,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 10, top: 10),
                child: Text(
                  "Your order: ${orderItems.length} items",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.green.shade200,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Column(
                      children: [
                        for (final item in orderItems)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(item.name),
                                Text("${item.amount} ${item.amountType}"),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              if (isDelivered) ...[
                Padding(
                  padding: const EdgeInsets.only(left: 10, top: 10),
                  child: Text(
                    "Delivered ${orderItemsDelivered.length} items",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.green.shade200,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Column(
                        children: [
                          for (final item in orderItemsDelivered)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(item.name),
                                  Text("${item.amount} ${item.amountType}"),
                                ],
                              ),
                            ),
                          if (orderItemsDelivered.isEmpty)
                            Text("No Items Delivered")
                        ],
                      ),
                    ),
                  ),
                ),
              ]
            ],
          ),
        ),
      ],
    ),
  );
}
