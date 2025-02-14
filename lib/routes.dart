import "package:flutter/material.dart";
import "package:smart_fridge/pages/accessibility_page.dart";

import "package:smart_fridge/pages/login_page.dart";
import "package:smart_fridge/pages/register_page.dart";
import "package:smart_fridge/pages/head_chef_home_page.dart";
import "package:smart_fridge/pages/fridge_items_page.dart";
import "package:smart_fridge/pages/healthsafety_page.dart";
import "package:smart_fridge/pages/orders_page.dart";
import "package:smart_fridge/pages/order_items_page.dart";
import "package:smart_fridge/pages/driver_dashboard_page.dart";
import "package:smart_fridge/pages/verification_page.dart";
import "package:smart_fridge/pages/delivery_items_page.dart";

abstract class Routes {
  // Login & Register pages
  static const login = "/";
  static const register = "/register";

  // General pages
  static const verification = "/verification-page";
  static const healthSafefy = "/health-safety-page";
  static const driverDashboard = "/driver-dashboard-page";
  static const headChefHome = "/head-chef-home-page";
  static const orders = "/orders-page";
  static const orderItems = "/order-items-page";
  static const fridgeItems = "/fridge-items-page";
  static const deliveryItems = "/delivery-items-page";

  // Extra pages
  static const accessibility = "/accessibility-page";

  ////

  static final Map<String, WidgetBuilder> appRoutes = {
    // Login & Register pages
    login: (context) => const LoginPage(),
    register: (context) => const RegisterPage(),

    // General pages
    verification: (context) => const VerificationPage(),
    healthSafefy: (context) => const HealthSafetyPage(),
    driverDashboard: (context) => const DriverDashboard(),
    headChefHome: (context) => const HeadChefHomePage(),
    orders: (context) => const OrdersPage(),
    orderItems: (context) => const OrderItemsPage(),
    fridgeItems: (context) => const FridgeItemsPage(),
    deliveryItems: (context) => const DeliveryItemsPage(),

    // Extra pages
    accessibility: (context) => const AccessibilityPage(),
  };
}
