import "package:flutter/material.dart";

import "package:smart_fridge/pages/driverdashboard_page.dart";
import "package:smart_fridge/pages/fridge_items_page.dart";
import "package:smart_fridge/pages/login_page.dart";
import "package:smart_fridge/pages/verification_page.dart";
import "package:smart_fridge/pages/healthsafety_page.dart";
import "package:smart_fridge/pages/orders_page.dart";
import "package:smart_fridge/pages/itemsorder_page.dart";

abstract class Routes {
  // Login & Register pages
  static const login = "/";
  static const register = "/register";

  // General pages
  static const verification = "/verification-page";

  static const health = "/healthsafety-page";

  static const dashboard = "/driverdashboard-page";

  static const orders = "/orders-page";

  static const itemsorder = "/itemsorder-page";

  static const fridgeItemsPage = "/fridge-items-page";
}

final Map<String, WidgetBuilder> appRoutes = {
  // Login & Register pages
  Routes.login: (context) => const LoginPage(),
  // TODO: Add registration
  // Routes.register: (context) => const RegistrationPage(),

  // General pages
  Routes.verification: (context) => const VerificationPage(),

  Routes.health: (context) => const HealthSafetyPage(),

  Routes.dashboard: (context) => const DriverDashboard(),

  Routes.orders: (context) => const OrdersPage(),

  Routes.itemsorder: (context) => const ItemsorderPage(),
  
  Routes.fridgeItemsPage: (context) => const FridgeItemsPage()
};