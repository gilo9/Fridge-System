import "package:provider/provider.dart";
import "package:flutter/material.dart";
import "package:flutter/services.dart" show SystemNavigator;

import "package:smart_fridge/theme.dart";
import "package:smart_fridge/routes.dart";
import "package:smart_fridge/helpers/theme_provider.dart";
import "package:smart_fridge/storage/cache_storage.dart";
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

  // Set the database ip config
  SmartDatabase.configs = DbConfigs(databaseIp: dbIp);

  // All good - run application
  return runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: Application(),
    ),
  );
}

class Application extends StatelessWidget {
  const Application({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(builder: (context, themeProvider, child) {
      return MaterialApp(
        initialRoute: Routes.login,
        routes: Routes.appRoutes,
        theme: themeProvider.colorBlindMode
            ? AppTheme.colourBlindTheme
            : AppTheme.theme,
      );
    });
  }
}
