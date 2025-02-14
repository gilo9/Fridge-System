import "package:flutter/material.dart";
import "package:flutter/services.dart";

import "package:smart_fridge/routes.dart";
import "package:smart_fridge/pages/delivery_items_page.dart" show OrderWithTokenExpiration;
import "package:smart_fridge/notifications/in_app_notification.dart";
import "package:smart_fridge/storage/cache_storage.dart";
import "package:smart_fridge/database/db_where_stmt.dart";
import "package:smart_fridge/database/smart_database.dart";
import "package:smart_fridge/models/fridge_access_code.dart";
import "package:smart_fridge/models/order.dart";

class VerificationPage extends StatefulWidget {
  const VerificationPage({super.key});

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  // Get `Order` from route arguments
  late final order = ModalRoute.of(context)?.settings.arguments as Order;

  final List<TextEditingController> controllers =
      List.generate(4, (index) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (index) => FocusNode());
  String inputText = "";

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < 4; i++) {
      controllers[i].addListener(_updateInput);
    }
  }

  @override
  void dispose() {
    for (int i = 0; i < 4; i++) {
      controllers[i].dispose();
      _focusNodes[i].dispose();
    }
    super.dispose();
  }

  void _onDigitEntered(String value, int index) {
    if (value.isNotEmpty && index < 3) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
  }

  Future<void> handlePaste(BuildContext context) async {
    ClipboardData? code = await Clipboard.getData(Clipboard.kTextPlain);

    if (code?.text?.length == 4) {
      for (int i = 0; i < 4; i++) {
        controllers[i].text = code!.text![i];
      }
    } else {
      if (context.mounted) {
        InAppNotification.showMessage(
          context,
          msg: "Invalid clipboard data format",
          color: Colors.red,
          duration: Duration(seconds: 2),
        );
      }
    }
  }

  Future<FridgeAccessCode?> getCode(BuildContext context) async {
    final accessCodes = await SmartDatabase.getData<FridgeAccessCode>({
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

    return accessCodes.firstOrNull;
  }

  void _updateInput() {
    String input = controllers.map((controller) => controller.text).join();
    setState(() {
      inputText = input;
    });
  }

  Container roundedRectangle(int index) {
    return Container(
      width: 50,
      height: 100,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(50.0),
      ),
      child: Center(
        child: SizedBox(
          height: 80,
          child: TextField(
            controller: controllers[index],
            focusNode: _focusNodes[index],
            style: const TextStyle(fontSize: 30),
            textAlign: TextAlign.center,
            maxLength: 1,
            onChanged: (value) => _onDigitEntered(value, index),
            onSubmitted: (value) => _onDigitEntered(value, index),
            decoration: InputDecoration(
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(50.0)),
              counterText: "",
              hintText: "",
              contentPadding: const EdgeInsets.symmetric(vertical: 25),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Access Fridge")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: <Widget>[
            const Text("Please enter the 4-Digit Fridge Code:"),
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              for (int i = 0; i < 4; i++) roundedRectangle(i),
            ]),
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              ElevatedButton(
                onPressed: () async => await handlePaste(context),
                child: const Text("Paste Code"),
              ),
              ElevatedButton(
                onPressed: () async {
                  final code = await getCode(context);
                  final success = code != null &&
                      code.validUntil.isAfter(DateTime.now()) &&
                      inputText == code.accessCode;

                  if (!context.mounted) return;

                  if (success) {
                    Navigator.of(context).pushNamed(Routes.deliveryItems,
                        arguments:
                            OrderWithTokenExpiration(order, code.validUntil));
                  } else {
                    InAppNotification.showMessage(
                      context,
                      msg: "Invalid Code",
                      color: Colors.red,
                      duration: Duration(seconds: 2),
                    );
                  }
                },
                child: const Text("Open Fridge"),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
