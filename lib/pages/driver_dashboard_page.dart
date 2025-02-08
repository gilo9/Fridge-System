import "dart:convert";

import "package:crypto/crypto.dart";
import "package:flutter/material.dart";
import "package:flutter/services.dart" show Clipboard, ClipboardData;
import "package:smart_fridge/database/db_where_stmt.dart";
import "package:smart_fridge/database/smart_database.dart";
import "package:smart_fridge/models/fridge.dart";

import "package:smart_fridge/routes.dart";
import "package:smart_fridge/helpers/datetime_helper.dart";
import "package:smart_fridge/notifications/in_app_notification.dart";
import "package:smart_fridge/models/order.dart";
import "package:smart_fridge/storage/in_app_storage.dart";

class DriverDashboard extends StatefulWidget {
  const DriverDashboard({super.key});

  @override
  State<DriverDashboard> createState() => _DriverDashboardState();
}

class _DriverDashboardState extends State<DriverDashboard> {
  List<Order> freeOrders = [];
  List<Order> acceptedOrders = [];
  Map<int, String> fridgeAddresses = {};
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
    if (InAppStorage.userId == null) {
      throw Exception("User is not logged in?!?!");
    }

    // TODO: possible to combine all statments below into a single query using updated AND/OR (conditional) logic & JOIN statement
    /// Not added due to lack of time :(
    final dbFreeOrders = await SmartDatabase.getData<Order>({
      // Order.status
      "Status": DbWhereStmt(
        condition: DatabaseWhereConditionEnum.and,
        action: DatabaseWhereActionEnum.equals,
        target: OrderStatus.created,
      ),
    });

    final dbAcceptedOrders = await SmartDatabase.getData<Order>({
      // Order.status
      "DriverId": DbWhereStmt(
        condition: DatabaseWhereConditionEnum.and,
        action: DatabaseWhereActionEnum.equals,
        target: InAppStorage.userId,
      ),
      // Order.status
      "Status": DbWhereStmt(
        condition: DatabaseWhereConditionEnum.and,
        action: DatabaseWhereActionEnum.equals,
        target: OrderStatus.assigned,
      ),
    });

    final fridgeIds = (<int>{
      ...dbFreeOrders.map((o) => o.fridgeId),
      ...dbAcceptedOrders.map((o) => o.fridgeId)
    }).toList();

    final dbFridges = fridgeIds.isNotEmpty
        ? await SmartDatabase.getData<Fridge>({
            // Fridge.id
            "Id": DbWhereStmt(
              condition: DatabaseWhereConditionEnum.and,
              action: DatabaseWhereActionEnum.inListInt,
              target: fridgeIds,
            ),
          })
        : <Fridge>[];

    // Convert fridges to Map<`Id`, `Address`>
    final dbFridgeAddresses = {for (final f in dbFridges) f.id: f.address};

    setState(() {
      freeOrders = dbFreeOrders;
      acceptedOrders = dbAcceptedOrders;
      fridgeAddresses = dbFridgeAddresses;
    });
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

  _getOrderCard(Order order, bool isAccepted) {
    return Row(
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
            Text("Address: ${fridgeAddresses[order.fridgeId]}"),
          ],
        ),
      ],
    );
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
          title: const Text("Orders"),
          bottom: TabBar(
            // TODO: if TabBar is used in more places, move the styles to theme (`AppTheme.theme -> tabBarTheme`)
            labelColor: Colors.green.shade700,
            indicatorColor: Colors.green.shade700,
            tabs: [
              const Tab(icon: Icon(Icons.local_offer), text: "Offers"),
              const Tab(icon: Icon(Icons.check_circle), text: "Accepted")
            ],
          ),
        ),
        body: TabBarView(
          children: [
            Center(
              child: freeOrders.isNotEmpty
                  ? Column(
                      children: [
                        SizedBox(height: 50),
                        for (final order in freeOrders)
                          _getOrderCard(order, false),
                      ],
                    )
                  : Text("There are no Orders"),
            ),
            Center(
              child: acceptedOrders.isNotEmpty
                  ? Column(children: [
                      SizedBox(height: 50),
                      for (final order in acceptedOrders)
                        _getOrderCard(order, true),
                    ])
                  : Text("There are no Orders"),
            ),
          ],
        ),
      ),
    );
  }
}
