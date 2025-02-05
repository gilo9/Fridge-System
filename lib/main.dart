import "package:flutter/material.dart";
import "package:flutter/services.dart" show SystemNavigator;

import "package:smart_fridge/application.dart";
import "package:smart_fridge/database/db_configs.dart";
import "package:smart_fridge/database/smart_database.dart";

void main() {
  // For how to provide database ip and other useful data check `README.md`
  const dbIp = String.fromEnvironment("DB_IP");

  if (dbIp.isEmpty) {
    // Database Ip not provided
    WidgetsFlutterBinding.ensureInitialized();
    FlutterError.reportError(FlutterErrorDetails(
      exception: "Database IP Not Provided",
      stack: StackTrace.current,
    ));

    // Simulate app crash (force-exit the application)
    SystemNavigator.pop();
    return;
  }

  // Set the databae ip config
  SmartDatabase.configs = DbConfigs(databaseIp: dbIp);

  // All good - run application
  return runApp(Application());
}
