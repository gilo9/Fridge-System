import "dart:async" show Timer;

import "package:flutter/material.dart";

import "package:smart_fridge/theme.dart";
import "package:smart_fridge/routes.dart";
import "package:smart_fridge/helpers/dialog_helper.dart";
import "package:smart_fridge/storage/cache_storage.dart";
import "package:smart_fridge/database/db_where_stmt.dart";
import "package:smart_fridge/database/smart_database.dart";
import "package:smart_fridge/models/fridge.dart";
import "package:smart_fridge/models/fridge_alert.dart";

class HeadChefHomePage extends StatefulWidget {
  const HeadChefHomePage({super.key});

  @override
  HeadChefHomePageState createState() => HeadChefHomePageState();
}

class HeadChefHomePageState extends State<HeadChefHomePage> {
  bool isLoading = false;

  Fridge? fridge;
  List<FridgeAlert> alerts = [];

  Timer? _timer;
  final updateInterval = const Duration(seconds: 10);

  @override
  void initState() {
    super.initState();
    getFridgeDetails().then((_) {
      getAnyAlerts();

      // After update every `interval`, check for new Alerts
      _timer = Timer.periodic(updateInterval, (timer) => getAnyAlerts());
    });
  }

  Future<void> getFridgeDetails() async {
    try {
      setState(() => isLoading = true);

      // Get Fridge data such as `name` & `address`
      final dbFridge = await SmartDatabase.getData<Fridge>({
        // Fridge.id
        "Id": DbWhereStmt(
          condition: DatabaseWhereConditionEnum.and,
          action: DatabaseWhereActionEnum.equals,
          target: CacheStorage.fridgeId!,
        ),
      });

      setState(() => fridge = dbFridge.firstOrNull);
    } catch (e) {
      // In case of error - unset fridge
      fridge = null;
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> getAnyAlerts() async {
    if (fridge == null) return;

    try {
      // Get all Active alerts for current `fridge`
      final dbAlerts = await SmartDatabase.getData<FridgeAlert>({
        // FridgeAlert.fridgeId
        "FridgeId": DbWhereStmt(
          condition: DatabaseWhereConditionEnum.and,
          action: DatabaseWhereActionEnum.equals,
          target: fridge!.id,
        ),
        // FridgeAlert.status
        "Status": DbWhereStmt(
          condition: DatabaseWhereConditionEnum.and,
          action: DatabaseWhereActionEnum.equals,
          target: AlertStatus.active.toString(),
        ),
      });

      setState(() => alerts = dbAlerts);
    } catch (e) {
      // In case of error - unset alerts
      setState(() => alerts = []);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async =>
          await DialogHelper.logoutPopup(context, didPop),
      child: Scaffold(
        appBar: AppBar(title: const Text("Head Chef Home")),
        body: isLoading
            ? Center(child: AppTheme.progressCircle)
            : Padding(
                padding: EdgeInsets.only(left: 16, right: 16),
                child: SingleChildScrollView(
                  child: Center(
                    child: Column(
                      children: [
                        AppTheme.getGradientIcon(Icons.home_rounded),
                        const SizedBox(height: 30),
                        if (fridge != null) ...[
                          Text("${fridge!.name} (ID: ${fridge!.id})",
                              textAlign: TextAlign.center),
                          // If address required on this page
                          // const SizedBox(height: 8),
                          // Text("Address:\n${fridge!.address}",
                          //     textAlign: TextAlign.center),
                          const SizedBox(height: 30),
                        ],
                        ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pushNamed(Routes.fridgeItems);
                          },
                          style: ElevatedButton.styleFrom(
                              fixedSize: Size(200, 60)),
                          child: Text("Fridge Items"),
                        ),
                        SizedBox(height: 30),
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            ElevatedButton(
                              onPressed: () {
                                Navigator.of(context).pushNamed(Routes.orders);
                              },
                              style: ElevatedButton.styleFrom(
                                fixedSize: Size(200, 60),
                                side: alerts.isNotEmpty
                                    ? BorderSide(
                                        color: Colors.redAccent.withAlpha(128),
                                        width: 3)
                                    : null,
                              ),
                              child: Text("Orders & History"),
                            ),
                            if (alerts.isNotEmpty)
                              Positioned(
                                right: 8,
                                top: 4,
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: Colors.red.withAlpha(224),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      alerts.length <= 10
                                          ? alerts.length.toString()
                                          : "10+",
                                      style: TextStyle(
                                          color: Colors.white, fontSize: 12),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        SizedBox(height: 30),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.of(context)
                                .pushNamed(Routes.healthSafefy);
                          },
                          style: ElevatedButton.styleFrom(
                              fixedSize: Size(200, 60)),
                          child: Text("Health & Safety Reports"),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
