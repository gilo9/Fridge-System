import "dart:io";

import "package:flutter/material.dart";

import "package:smart_fridge/routes.dart";
import "package:smart_fridge/database/smart_database.dart";
import "package:smart_fridge/database/db_where_stmt.dart";
import "package:smart_fridge/storage/in_app_storage.dart";
import "package:smart_fridge/helpers/datetime_helper.dart";
import "package:smart_fridge/notifications/in_app_notification.dart";
import "package:smart_fridge/models/order.dart";
import "package:smart_fridge/models/current_order.dart";
import "package:smart_fridge/theme.dart";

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
    // .then((_) => _getCurrentOrder());
  }

  Future<void> _getOrders() async {
    try {
      setState(() => isLoading = true);
      final dbOrders = await SmartDatabase.getData<Order>({
        // Order.fridgeId
        "FridgeId": DbWhereStmt(
          condition: DatabaseWhereConditionEnum.and,
          action: DatabaseWhereActionEnum.equals,
          target: InAppStorage.fridgeId,
        ),
      });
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

  // Future<void> _getCurrentOrder() async {
  //   List<CurrentOrder> items = [];
  //   final File file = File("/storage/emulated/0/Documents/CurrentOrder.txt");
  //   currentOrder = [];

  //   if (await file.exists()) {
  //     List<String> fileLines = await file.readAsLines();
  //     for (int i = 0; i < fileLines.length; i++) {
  //       List<String> lineSplit = fileLines[i].split(":");
  //       List<String> itemName = lineSplit[1].split(",");
  //       CurrentOrder orderSave = CurrentOrder(
  //         id: 0,
  //         fridgeId: InAppStorage.fridgeId!,
  //         item: itemName[0].replaceAll(" ", ""),
  //         amount: int.parse(lineSplit[2]),
  //       );
  //       items.add(orderSave);
  //     }
  //   }

  //   setState(() => currentOrder = items);
  //   print("here $orders");
  // }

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
      CurrentOrder holdOrder = CurrentOrder(
        id: 0,
        fridgeId: InAppStorage.fridgeId!,
        item: hold[0],
        amount: int.parse(hold[1]),
      );
      newOrder.add(holdOrder);
    }
    // _completeOrder(context, newOrder);
  }

  // void _completeOrder(BuildContext context, List<CurrentOrder> order) async {
  //   if (order != []) {
  //     final File file =
  //         File("/storage/emulated/0/Documents/order${orders.length + 1}.txt");
  //     print(file.path);
  //     String orderList = "";
  //     for (int i = 0; i < order.length; i++) {
  //       await file.writeAsString(
  //           "Item Name: ${order[i].item},   Amount: ${order[i].amount}\n",
  //           mode: FileMode.append);
  //       orderList += ("${order[i].item}.${order[i].amount},");
  //     }

  //     if (order == currentOrder) {
  //       final now = DateTime.now();
  //       orderList = orderList.substring(0, orderList.length - 1);
  //       final newOrder = Order(
  //         id: 0,
  //         fridgeId: InAppStorage.fridgeId!,
  //         itemList: orderList,
  //         orderDate: now,
  //         driverId: null,
  //         status: OrderStatus.created,
  //       );

  //       await SmartDatabase.insertData(newOrder);

  //       // final File file =
  //       //     File("/storage/emulated/0/Documents/CurrentOrder.txt");
  //       // file.writeAsStringSync("");

  //       // _getCurrentOrder();
  //       _getOrders();

  //       if (context.mounted) {
  //         InAppNotification.showMessage(
  //           context,
  //           msg: "Success: order${orders.length + 1}.txt added to Documents",
  //           color: Colors.lightBlueAccent,
  //         );
  //       }
  //     }
  //   } else {
  //     InAppNotification.showMessage(
  //       context,
  //       msg: "Order is empty",
  //       color: Colors.lightBlueAccent,
  //     );
  //   }
  // }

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
                    DatetimeHelper.dateToStr(order.orderDate),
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
    if (isLoading) return Center(child: AppTheme.progressCircle);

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
                                // Prevent full width
                                mainAxisSize:
                                    MainAxisSize.min, 
                                children: [
                                  IconButton(
                                    onPressed: () {},
                                    // _completeOrder(context, currentOrder),
                                    icon: Icon(Icons.playlist_add_check_circle,
                                        color: Colors.cyan.shade800, size: 32),
                                  ),
                                  IconButton(
                                    onPressed: () async {
                                      await Navigator.of(context)
                                          .pushNamed(Routes.orderItems);

                                      // Get items from DB
                                      await _getOrders();
                                      // await _getCurrentOrder();
                                      // Page update
                                      setState(() {});
                                    },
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
      appBar: AppBar(title: const Text("Orders and History")),
      body: _getBody(),
    );
  }
}
