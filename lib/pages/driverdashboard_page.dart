import "dart:convert";

import "package:crypto/crypto.dart";
import "package:flutter/material.dart";
import "package:flutter/services.dart";

import "package:smart_fridge/routes.dart";
import "package:smart_fridge/helpers/datetime_helper.dart";
import "package:smart_fridge/notifications/in_app_notification.dart";
import "package:smart_fridge/models/order.dart";

class DriverDashboard extends StatefulWidget {
  const DriverDashboard({super.key});

  @override
  State<DriverDashboard> createState() => _DriverDashboardState();
}

class _DriverDashboardState extends State<DriverDashboard> {
  List<Order> orders = [];
  String _token = "";

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  void _acceptOrder(Order order) {
    setState(() {
      // orders[order.id].isAccpeted = true;
    });
  }

  Future<void> _loadOrders() async {
    Order order1 = Order(
      id: 0,
      itemList: "Eggs 5,\n Potatoes 6",
      orderDate: DateTime.now(),
      fridgeId: 1,
    );
    Order order2 = Order(
      id: 1,
      itemList: "Chicken 5,\n Milk 2",
      orderDate: DateTime.now(),
      fridgeId: 2,
    );
    Order order3 = Order(
      id: 2,
      itemList: "Pie 5,\n Juice 4",
      orderDate: DateTime.now(),
      fridgeId: 1,
    );
    orders.addAll([order1, order2, order3]);
    // orders = await (SmartDatabase.getData<Order>({}));
    setState(() {});
  }

  void copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    InAppNotification.showMessage(context,
        msg: "Code copied to clipboard", color: Colors.greenAccent);
  }

  _orderScreen(BuildContext context, Order order, bool isAccepted) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Order: ${order.id}"),
          content: Text("Items: ${order.itemList}"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text("Close"),
            ),
            isAccepted
                ? TextButton(
                    onPressed: () {
                      _jwtCreator("${order.id}", DateTime.now());
                      InAppNotification.showMessage(context,
                          msg: "Code is now active for 10 minutes",
                          color: Colors.lightBlueAccent);
                      Navigator.of(context).pushNamed(Routes.verification);
                      copyToClipboard(_token);
                    },
                    child: Text("Copy Code & Access Fridge"),
                  )
                : TextButton(
                    onPressed: () {
                      InAppNotification.showMessage(context,
                          msg: "Order is not in Accepted Tab",
                          color: Colors.lightBlueAccent);
                    },
                    child: Text("Accept Order"),
                  ),
          ],
        );
      },
    );
  }

  _createOrder(Order order, bool isAccepted) {
    Column r = Column(mainAxisAlignment: MainAxisAlignment.start, children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text("Order #${order.id}"),
          FloatingActionButton(
            onPressed: () {
              _orderScreen(context, order, isAccepted);
            },
            tooltip: "View Order",
            child: Text("View", textAlign: TextAlign.center),
          ),
          Column(
            children: [
              Text(
                "Date: ${DatetimeHelper.dateToStr(order.orderDate)}",
                textAlign: TextAlign.center,
              ),
              Text("Loc: ${order.fridgeId} ..."),
            ],
          ),
        ],
      ),
      SizedBox(height: 30),
    ]);
    return (r);
  }

  void _tokenGenerator(Order o) {
    setState(() {
      _token = _jwtCreator(
          "${o.id}", DateTime.now().add(const Duration(minutes: 10)));
    });
  }

  String _jwtCreator(final String userId, final DateTime expiryDate) {
    final jwt = {
      "userId": userId,
      "expiresAt": expiryDate.toIso8601String(),
    };

    final jwtJson = jsonEncode(jwt);
    final jwtBytes = utf8.encode(jwtJson);
    final hash = sha256.convert(jwtBytes).toString();
    // Generate a random OTP (6-digit)
    //final chunk = Random.secure().nextInt(hash.length);
    final otp = hash.substring(hash.length - 4, hash.length);
    _token = otp;

    return otp;
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.cyan,
          title: const Text("Orders"),
          centerTitle: true,
          bottom: TabBar(
            tabs: [
              Tab(
                icon: Icon(Icons.local_offer),
                text: "Offers",
              ),
              Tab(icon: Icon(Icons.check_circle), text: "Accepted")
            ],
          ),
        ),
        body: TabBarView(
          children: [
            Center(
              child: orders.isNotEmpty
                  ? Column(
                      children: [
                        SizedBox(
                          height: 50,
                        ),
                        for (Order o in orders)
                          if (o.fridgeId % 2 == 0) _createOrder(o, false),
                      ],
                    )
                  : const Center(child: Text("There are no Orders")),
            ),
            orders.isNotEmpty
                ? Center(
                    child: Column(children: [
                    SizedBox(height: 50),
                    for (Order o in orders)
                      if (o.fridgeId % 2 == 1) _createOrder(o, true),
                  ]))
                : const Center(child: Text("There are no Orders")),
          ],
        ),
      ),
    );
  }
}
