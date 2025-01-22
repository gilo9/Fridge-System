import "package:flutter/material.dart";
import "package:smart_fridge/routes.dart";

class Application extends StatelessWidget {
  const Application({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      initialRoute: Routes.login,
      routes: appRoutes,
      theme: ThemeData(
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.cyan.shade800,
            foregroundColor: Colors.indigo.shade200,
          ),
        ),
      ),
    );
  }
}
