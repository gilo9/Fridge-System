import "dart:io";

import "package:intl/intl.dart";
import "package:flutter/material.dart";

import "package:smart_fridge/notifications/in_app_notification.dart";
import "package:smart_fridge/database/smart_database.dart";
import "package:smart_fridge/models/current_order.dart";
import "package:smart_fridge/models/order.dart";
import "package:smart_fridge/routes.dart";

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  List<Order> orders = [];
  List<CurrentOrder> currentOrder = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _getOrders();
    _getCurrentOrder();
  }

  void _getOrders() async {
    try {
      setState(() => isLoading = true);
      final dbOrders = await SmartDatabase.getData<Order>();
      if (context.mounted) {
        setState(() => orders = dbOrders);
        print("here $orders");
      }
    } catch (e) {
      // In case of error - unset loaded items
      orders = [];
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _getCurrentOrder() async {
    final current = await SmartDatabase.getData<CurrentOrder>();
    if (context.mounted) {
      setState(() => currentOrder = current);
      print("here $orders");
    }
  }

  List<String> _splitOrder(String items) {
    List<String> itemList = [];
    if (items != "") itemList = items.split(",");
    return itemList;
  }

  void _renewOrder(Order order) async {
    List<CurrentOrder> newOrder = [];
    List<String> stringOrder = [];

    stringOrder = _splitOrder(order.itemList);

    for (int i = 0; i < stringOrder.length; i++) {
      List<String> hold = [];
      hold = stringOrder[i].split(".");
      CurrentOrder holdOrder =
          CurrentOrder(id: 0, item: hold[0], amount: int.parse(hold[1]));
      newOrder.add(holdOrder);
    }
    _completeOrder(context, newOrder);
  }

  void _completeOrder(BuildContext context, List<CurrentOrder> order) async {
    _getCurrentOrder();
    if (order != []) {
      final File file =
      File("/storage/emulated/0/Documents/order${orders.length + 1}.txt");
      print(file.path);
      String orderList = "";
      for (int i = 0; i < order.length; i++) {
        await file.writeAsString(
            "Item Name: ${order[i].item},   Amount: ${order[i].amount}\n",
            mode: FileMode.append);
        orderList += ("${order[i].item}.${order[i].amount},");
      }
      if (order == currentOrder) {
        final now = DateTime.now();
        orderList = orderList.substring(0, orderList.length - 1);
        final newOrder = Order(id: 0, itemList: orderList, orderDate: now);

        final success = await SmartDatabase.insertData(newOrder);

        // TODO: Does deleteAllTableData expected to remove something here?
        // No - deletes the data in the current order table after the order is sent and the order is added to order table
        // removed your changes, the data needs to be deleted after the order is sent to allow the user to create a new order
        await SmartDatabase.deleteAllTableData<CurrentOrder>();
        _getCurrentOrder();
        _getOrders();

        InAppNotification.showMessage(context, msg: "Success: order${orders.length + 1}.txt added to Documents");

      }
    } else {
      InAppNotification.showMessage(context, msg: "Order is empty");

    }
  }

  String _formatDate(DateTime date) => DateFormat("dd/MM/yyyy").format(date);

  Widget _getItemCard(Order order) {
    return Card(
      color: Colors.white70,
      child: SizedBox(
        width: 350,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: SizedBox(
                child: ListTile(
                  title: Text(
                    "Order #${order.id}",
                    style: TextStyle(
                      fontSize: 25.0,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  subtitle: Text(
                    _formatDate(order.orderDate),
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      fontSize: 15.0,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min, // Prevent full width
                    children: [
                      IconButton(
                        onPressed: () => _renewOrder(order),
                        icon: Icon(Icons.autorenew,
                            color: Colors.cyan.shade800, size: 32),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Card(
              color: Colors.white54,
              child: SizedBox(
                width: 350,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final item in _splitOrder(order.itemList))
                        Text(
                          item,
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontSize: 17.0,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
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
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            child: Column(
              children: [
                Card(
                  color: Colors.white54,
                  child: SizedBox(
                    width: 350,
                    child: Column(
                      children: [
                        Card(
                          color: Colors.white70,
                          child: SizedBox(
                            width: 350,
                            child: ListTile(
                              title: Text(
                                "Order #${orders.length + 1}",
                                style: TextStyle(
                                  fontSize: 25.0,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              subtitle: Text(
                                "Your Order (${currentOrder.length} items)",
                                style: TextStyle(
                                  fontSize: 15.0,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize:
                                    MainAxisSize.min, // Prevent full width
                                children: [
                                  IconButton(
                                    onPressed: () =>
                                        _completeOrder(context, currentOrder),
                                    icon: Icon(Icons.playlist_add_check_circle,
                                        color: Colors.cyan.shade800, size: 32),
                                  ),
                                  IconButton(
                                    onPressed: () => Navigator.of(context)
                                        .pushNamed(Routes.itemsorder),
                                    icon: Icon(Icons.arrow_right_alt,
                                        color: Colors.cyan.shade800, size: 40),
                                  )
                                ],
                              ),
                            ),
                          ),
                        ),
                        Card(
                          color: Colors.lightGreen,
                          child: SizedBox(
                            width: 300,
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (final item in currentOrder)
                                    Text(
                                      "${item.item}: ${item.amount}",
                                      textAlign: TextAlign.left,
                                      style: TextStyle(
                                        fontSize: 20.0,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (final order in orders) _getItemCard(order),
                  if (orders.isEmpty) Text("No Previous Orders")
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.cyan,
        title: Text("Orders and History"),
        centerTitle: true,
      ),
      body: _getBody(),
    );
  }
}
