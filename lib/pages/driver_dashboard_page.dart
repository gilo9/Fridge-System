import "dart:math" show Random;

import "package:flutter/material.dart";
import "package:flutter/services.dart" show Clipboard, ClipboardData;

import "package:smart_fridge/theme.dart";
import "package:smart_fridge/routes.dart";
import "package:smart_fridge/helpers/date_helper.dart";
import "package:smart_fridge/helpers/dialog_helper.dart";
import "package:smart_fridge/notifications/in_app_notification.dart";
import "package:smart_fridge/storage/cache_storage.dart";
import "package:smart_fridge/database/db_where_stmt.dart";
import "package:smart_fridge/database/smart_database.dart";
import "package:smart_fridge/models/fridge.dart";
import "package:smart_fridge/models/order.dart";
import "package:smart_fridge/models/order_item.dart";
import "package:smart_fridge/models/fridge_access_code.dart";

class DriverDashboard extends StatefulWidget {
  const DriverDashboard({super.key});

  @override
  State<DriverDashboard> createState() => _DriverDashboardState();
}

class _DriverDashboardState extends State<DriverDashboard> {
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

  Future<void> acceptOrder(BuildContext context, Order order) async {
    if (CacheStorage.userId == null) {
      throw Exception("User is not logged in?!?!");
    }

    final updatedOrder = Order(
      id: order.id,
      fridgeId: order.fridgeId,
      itemList: order.itemList,
      deliveredItemList: order.deliveredItemList,
      orderDate: order.orderDate,
      deliveredDate: order.deliveredDate,
      driverId: CacheStorage.userId!,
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
    if (CacheStorage.userId == null) {
      throw Exception("User is not logged in?!?!");
    }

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
        target: CacheStorage.userId,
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
        target: CacheStorage.userId,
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

  void _orderScreen(BuildContext context, Order order) {
    final List<OrderItem> orderItems = OrderItem.fromJsonList(order.itemList);
    final List<OrderItem> orderItemsDelivered =
        OrderItem.fromJsonList(order.deliveredItemList);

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
                  Text("Order Items:"),
                  for (final item in orderItems)
                    Text("${item.name} ${item.amount} ${item.amountType}"),
                  if (order.status == OrderStatus.delivered) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text("Delivered Items:"),
                    ),
                    for (final item in orderItemsDelivered)
                      Text("${item.name} ${item.amount} ${item.amountType}"),
                    if (orderItemsDelivered.isEmpty) Text("No Items Delivered.")
                  ]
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
                              onPressed: () async =>
                                  await _createAndSaveToken(context, order),
                              child: Text("Access Fridge"),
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

  Future<void> _createAndSaveToken(BuildContext context, Order order) async {
    final accessCode = await SmartDatabase.getData<FridgeAccessCode>({
      // FridgeAccessCode.orderId
      "OrderId": DbWhereStmt(
        condition: DatabaseWhereConditionEnum.and,
        action: DatabaseWhereActionEnum.equals,
        target: order.id,
      ),
      // FridgeAccessCode.fridgeId
      "FridgeId": DbWhereStmt(
        condition: DatabaseWhereConditionEnum.and,
        action: DatabaseWhereActionEnum.equals,
        target: order.fridgeId,
      ),
      // FridgeAccessCode.driverId
      "DriverId": DbWhereStmt(
        condition: DatabaseWhereConditionEnum.and,
        action: DatabaseWhereActionEnum.equals,
        target: CacheStorage.userId!,
      ),
    });

    final existingAccessCode = accessCode.firstOrNull;
    final newAccessCode = existingAccessCode == null;

    _token = _generateRandomToken();
    final validUntilTime = DateTime.now().add(Duration(minutes: 10));

    var success = false;
    if (newAccessCode) {
      final fridgeAccessCode = FridgeAccessCode(
        id: 0,
        fridgeId: order.fridgeId,
        orderId: order.id,
        accessCode: _token,
        validUntil: validUntilTime,
        driverId: CacheStorage.userId!,
      );

      success = await SmartDatabase.insertData(fridgeAccessCode) != null;
    } else {
      // If access code already existed - update it
      final updatedAccessCode = FridgeAccessCode(
        id: existingAccessCode.id,
        fridgeId: existingAccessCode.fridgeId,
        orderId: existingAccessCode.orderId,
        accessCode: _token,
        validUntil: validUntilTime,
        driverId: existingAccessCode.driverId,
      );
      await SmartDatabase.updateData(updatedAccessCode);
      success = true;
    }

    // Save in cache storage & clipboard
    CacheStorage.driverCacheCodes[order.id] = _token;
    Clipboard.setData(ClipboardData(text: _token));

    if (context.mounted) {
      InAppNotification.showSuccessOrFailure(
        context,
        isSuccess: success,
        successMsg: "Code ${newAccessCode ? "Saved" : "Updated"}",
        failureMsg: "Unexpected Error when creating Fridge Access Code",
      );

      if (success) {
        // Close the popup
        Navigator.of(context).pop();

        // Go to next page
        final orderDelivered = await Navigator.of(context)
            .pushNamed(Routes.verification, arguments: order);

        // If got `true` passing from inside, means order delivered, need to update the page
        if (orderDelivered == true) _loadOrders();
      }
    }
  }

  String _generateRandomToken() {
    const tokenLength = 4;
    const chars =
        "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
    Random rnd = Random();
    return String.fromCharCodes(Iterable.generate(
      tokenLength,
      (_) => chars.codeUnitAt(rnd.nextInt(chars.length)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async =>
          await DialogHelper.logoutPopup(context, didPop),
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: const Text("Driver Dashboard"),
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
                        for (final order in acceptedOrders)
                          _getOrderCard(order),
                      ])
                    : Text("There are no Orders"),
              ),
              Center(
                child: deliveredOrders.isNotEmpty
                    ? Column(children: [
                        for (final order in deliveredOrders)
                          _getOrderCard(order),
                      ])
                    : Text("There are no Orders"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
