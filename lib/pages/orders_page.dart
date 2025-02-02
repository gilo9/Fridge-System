import "package:intl/intl.dart";
import "package:flutter/material.dart";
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

  @override
  void initState() {
    super.initState();
    _getOrders();
    _getCurrentOrder();
  }

  void _getOrders() async {
    final dbOrders = await SmartDatabase.getData<Order>();
    if (context.mounted) {
      setState(() => orders = dbOrders);
      print("here $orders");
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

  String _formatDate(DateTime date) => DateFormat("dd/MM/yyyy").format(date);

  Widget _getItemCard(Order order) {
    return Card(
      color: Colors.white70,
      child: SizedBox(
        width: 350,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: 10),
            Text(
              "Order#${order.id}",
              textAlign: TextAlign.left,
              style: TextStyle(
                fontSize: 20.0,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              _formatDate(order.orderDate),
              textAlign: TextAlign.left,
              style: TextStyle(
                fontSize: 15.0,
                fontWeight: FontWeight.w500,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.cyan,
        title: Text("Orders and History"),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: <Widget>[
            SizedBox(
                height: 140,
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).pushNamed(Routes.itemsorder);
                      },
                      child: Card(
                        color: Colors.white70,
                        child: SizedBox(
                          width: 350,
                          child: Column(
                            children: [
                              Card(
                                color: Colors.white54,
                                child: SizedBox(
                                  width: 350,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        "Order #${orders.length}",
                                        textAlign: TextAlign.left,
                                        style: TextStyle(
                                          fontSize: 25.0,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      Text(
                                        "Your Order (${currentOrder.length} items)",
                                        textAlign: TextAlign.left,
                                        style: TextStyle(
                                          fontSize: 15.0,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Card(
                                color: Colors.lightGreen,
                                child: SizedBox(
                                  width: 300,
                                  child: SingleChildScrollView(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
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
                    ),
                  ],
                )),
            SizedBox(
              height: 400,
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
      ),
    );
  }
}
