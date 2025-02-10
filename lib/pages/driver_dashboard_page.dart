import "dart:convert";
import "dart:math";

import "package:crypto/crypto.dart";
import "package:flutter/material.dart";
import "package:flutter/services.dart" show Clipboard, ClipboardData;
import "package:flutter_secure_storage/flutter_secure_storage.dart";
import "package:smart_fridge/database/db_where_stmt.dart";
import "package:smart_fridge/database/smart_database.dart";
import "package:smart_fridge/models/fridge.dart";
import "package:smart_fridge/models/order_item.dart";

import "package:smart_fridge/routes.dart";
import "package:smart_fridge/helpers/date_helper.dart";
import "package:smart_fridge/notifications/in_app_notification.dart";
import "package:smart_fridge/models/order.dart";
import "package:smart_fridge/storage/in_app_storage.dart";
import "package:smart_fridge/theme.dart";

class DriverDashboard extends StatefulWidget {
  const DriverDashboard({super.key});

  @override
  State<DriverDashboard> createState() => _DriverDashboardState();
}

class _DriverDashboardState extends State<DriverDashboard> {
  final secureStorage = FlutterSecureStorage();
  List<Order> freeOrders = [];
  List<Order> acceptedOrders = [];
  List<Order> deliveredOrders = [];
  Map<int, String> fridgeAddresses = {};
  String _token = "";

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> save(Order o) async {
    final DateTime expDate = DateTime.now().add(const Duration(minutes: 10));
    await secureStorage.write(
        key: "code:${InAppStorage.userId}",
        value: "code: $_token, expDate: $expDate");
  }

  Future<void> acceptOrder(BuildContext context, Order order) async {
    // if (InAppStorage.userId == null) {
    //   throw Exception("User is not logged in?!?!");
    // }

    final updatedOrder = Order(
      id: order.id,
      fridgeId: order.fridgeId,
      itemList: order.itemList,
      orderDate: order.orderDate,
      deliveredDate: order.deliveredDate,
      driverId: InAppStorage.userId!,
      status: OrderStatus.assigned,
    );

    final success = await SmartDatabase.updateData(updatedOrder);
    if (context.mounted) {
      InAppNotification.showSuccessOrFailure(
        context,
        isSuccess: success,
        failureMsg: "Unexpected error happened during order update",
      );
    }

    if (success) {
      if (context.mounted) Navigator.of(context).pop();
      await _loadOrders();
    }
  }

  Future<void> _loadOrders() async {
    // if (InAppStorage.userId == null) {
    //   throw Exception("User is not logged in?!?!");
    // }

    // TODO: possible to combine all statements below into a single query using updated AND/OR (conditional) logic & JOIN statement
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

    final dbDeliveredOrders = await SmartDatabase.getData<Order>({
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
        target: OrderStatus.delivered,
      ),
    });

    final fridgeIds = (<int>{
      ...dbFreeOrders.map((o) => o.fridgeId),
      ...dbAcceptedOrders.map((o) => o.fridgeId),
      ...dbDeliveredOrders.map((o) => o.fridgeId)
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
      deliveredOrders = dbDeliveredOrders;
      fridgeAddresses = dbFridgeAddresses;
    });
  }

  void copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    InAppNotification.showMessage(context,
        msg: "Code copied", color: Colors.greenAccent);
  }

  void _orderScreen(BuildContext context, Order order) {
    final List<OrderItem> orderItems = (jsonDecode(order.itemList) as List)
        .map((e) => OrderItem.fromJson(e))
        .toList();

    showDialog(
      context: context,
      // Make background just a little darker
      barrierColor: Colors.black.withAlpha(64),
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Order: ${order.id}"),
          content: SingleChildScrollView(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Items:"),
                  for (final orderItem in orderItems)
                    Text(
                        "${orderItem.name} ${orderItem.amount} ${orderItem.amountType}"),
                ]),
          ),
          actions: [
            order.status != OrderStatus.delivered
                ? Row(
                    children: [
                      ElevatedButton(
                        onPressed: Navigator.of(context).pop,
                        style: AppTheme.buttonStyle["secondary"],
                        child: Text("Close"),
                      ),
                      SizedBox(width: 20),
                      order.status == OrderStatus.assigned
                          ? ElevatedButton(
                              onPressed: () {
                                // Close the popup
                                Navigator.of(context).pop();

                                _tokenGenerator(order);
                                copyToClipboard(_token);
                                Navigator.of(context)
                                    .pushNamed(Routes.verification,
                                        arguments: order)
                                    .then((value) {
                                  if (value == true) {
                                    // If got `true` passing from inside, means order delivered, need to update the page
                                    _loadOrders();
                                  }
                                });
                              },
                              child: Text("Copy Code &\nAccess Fridge"),
                            )
                          : ElevatedButton(
                              onPressed: () async =>
                                  await acceptOrder(context, order),
                              child: Text("Accept Order"),
                            ),
                    ],
                  )
                : ElevatedButton(
                    onPressed: Navigator.of(context).pop,
                    style: AppTheme.buttonStyle["secondary"],
                    child: Text("Close"),
                  ),
          ],
        );
      },
    );
  }

  Widget _getOrderCard(Order order) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text("Order #${order.id}"),
          ElevatedButton(
            onPressed: () => _orderScreen(context, order),
            child: Text("View", textAlign: TextAlign.center),
          ),
          SizedBox(
            width: 160,
            child: Column(
              children: [
                Text(
                  "Date: ${DateHelper.dateToStr(order.orderDate)}",
                  textAlign: TextAlign.center,
                ),
                Text(
                  "Address: ${fridgeAddresses[order.fridgeId]}",
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _tokenGenerator(Order o) {
    _token =
        _jwtCreator("${o.id}", DateTime.now().add(const Duration(minutes: 10)));
    save(o);
  }

  String _jwtCreator(final String userId, final DateTime expiryDate) {
    final jwt = {
      "userId": userId,
      "expiresAt": expiryDate.toIso8601String(),
    };

    final jwtJson = jsonEncode(jwt);
    final jwtBytes = utf8.encode(jwtJson);
    final hash = sha256.convert(jwtBytes).toString();
    // Generate a random OTP (4-digit)
    final int a = Random.secure().nextInt(hash.length);
    final String otp;
    if (a >= hash.length - 4) {
      otp = hash.substring(a - 4, a);
    } else {
      otp = hash.substring(a, a + 4);
    }

    return otp;
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Orders"),
          actions: [
            ElevatedButton(
              onPressed: () async {
                await _loadOrders();
              },
              child: Text("Refresh"),
            )
          ],
          bottom: TabBar(
            // TODO: if TabBar is used in more places, move the styles to theme (`AppTheme.theme -> tabBarTheme`)
            labelColor: Colors.green.shade700,
            indicatorColor: Colors.green.shade700,
            tabs: [
              const Tab(icon: Icon(Icons.local_offer), text: "Offers"),
              const Tab(icon: Icon(Icons.check_circle), text: "Accepted"),
              const Tab(icon: Icon(Icons.done), text: "Delivered"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            Center(
              child: freeOrders.isNotEmpty
                  ? Column(
                      children: [
                        for (final order in freeOrders) _getOrderCard(order),
                      ],
                    )
                  : Text("There are no Orders"),
            ),
            Center(
              child: acceptedOrders.isNotEmpty
                  ? Column(children: [
                      for (final order in acceptedOrders) _getOrderCard(order),
                    ])
                  : Text("There are no Orders"),
            ),
            Center(
              child: deliveredOrders.isNotEmpty
                  ? Column(children: [
                      for (final order in deliveredOrders) _getOrderCard(order),
                    ])
                  : Text("There are no Orders"),
            ),
          ],
        ),
      ),
    );
  }
}
