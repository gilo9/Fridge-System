import "package:flutter/material.dart";

import "package:smart_fridge/pages/driver_dashboard_page.dart";
import "package:smart_fridge/pages/fridge_items_page.dart";
import "package:smart_fridge/pages/login_page.dart";
import "package:smart_fridge/pages/register_page.dart";
import "package:smart_fridge/pages/verification_page.dart";
import "package:smart_fridge/pages/healthsafety_page.dart";
import "package:smart_fridge/pages/orders_page.dart";
import "package:smart_fridge/pages/items_order_page.dart";

abstract class Routes {
  // Login & Register pages
  static const login = "/";
  static const register = "/register";

  // General pages
  static const verification = "/verification-page";
  static const healthSafefy = "/health-safety-page";
  static const driverDashboard = "/driver-dashboard-page";
  static const orders = "/orders-page";
  static const itemsOrder = "/items-order-page";
  static const fridgeItemsPage = "/fridge-items-page";

  ////

  static final Map<String, WidgetBuilder> appRoutes = {
    // Login & Register pages
    login: (context) => const LoginPage(),
    register: (context) => const RegisterPage(),

    // General pages
    verification: (context) => const VerificationPage(),
    healthSafefy: (context) => const HealthSafetyPage(),
    driverDashboard: (context) => const DriverDashboard(),
    orders: (context) => const OrdersPage(),
    itemsOrder: (context) => const ItemsorderPage(),
    fridgeItemsPage: (context) => const FridgeItemsPage()
  };
}
