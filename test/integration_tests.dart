import "package:flutter_test/flutter_test.dart";
import "package:integration_test/integration_test.dart";

import "package:flutter/material.dart";
import "package:smart_fridge/main.dart" as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group("Integration Tests - Smart Fridge App", () {
    testWidgets("App launches and displays Login Page",
        (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();
      expect(find.text("Login"), findsOneWidget);
    });

    testWidgets("App launches and displays Login Page",
        (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();
      expect(find.text("Login"), findsOneWidget);
    });

    testWidgets("Login with driver credentials", (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(Key("email")), "driver@driver.com");
      await tester.enterText(find.byKey(Key("password")), "123456");
      await tester.tap(find.byKey(Key("loginButton")));
      await tester.pumpAndSettle();
      expect(find.text("Driver DashBoard"), findsOneWidget);
    });

    testWidgets("Login with headChef credentials", (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(Key("email")), "headchef@gmail.com");
      await tester.enterText(find.byKey(Key("password")), "123456");
      await tester.tap(find.byKey(Key("loginButton")));
      await tester.pumpAndSettle();
      expect(find.text("Head Chef Home"), findsOneWidget);
    });

    testWidgets("Login with invalid credentials displays error message",
        (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(Key("email")), "invalid@example.com");
      await tester.enterText(find.byKey(Key("password")), "wrongpass");
      await tester.tap(find.byKey(Key("loginButton")));
      await tester.pumpAndSettle();
      expect(find.text("Invalid credentials"), findsOneWidget);
    });

    testWidgets("Logout redirects to Login Page", (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(Key("email")), "driver@driver.com");
      await tester.enterText(find.byKey(Key("password")), "123456");
      await tester.tap(find.byKey(Key("loginButton")));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key("logoutButton")));
      await tester.pumpAndSettle();
      expect(find.text("Login"), findsOneWidget);
    });

    testWidgets("Navigation to Settings Page works",
        (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(Key("email")), "driver@driver.com");
      await tester.enterText(find.byKey(Key("password")), "123456");
      await tester.tap(find.byKey(Key("loginButton")));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key("settingsButton")));
      await tester.pumpAndSettle();
      expect(find.text("Settings"), findsOneWidget);
    });

    testWidgets("Theme toggling works", (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key("themeToggleButton")));
      await tester.pumpAndSettle();
      expect(Theme.of(tester.element(find.byType(MaterialApp))).brightness,
          equals(Brightness.dark));
    });
  });
}
