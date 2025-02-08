import "package:flutter/material.dart";

import "package:smart_fridge/pages/driverdashboard_page.dart";
import "package:smart_fridge/pages/fridge_items_page.dart";
import "package:smart_fridge/pages/login_page.dart";
import "package:smart_fridge/pages/register_page.dart";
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

  ////

  static final Map<String, WidgetBuilder> appRoutes = {
    // Login & Register pages
    login: (context) => const LoginPage(),
    register: (context) => const RegisterPage(),

    // General pages
    verification: (context) => const VerificationPage(),
    health: (context) => const HealthSafetyPage(),
    dashboard: (context) => const DriverDashboard(),
    orders: (context) => const OrdersPage(),
    itemsorder: (context) => const ItemsorderPage(),
    fridgeItemsPage: (context) => const FridgeItemsPage()
  };
}
