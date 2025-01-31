import "package:flutter/material.dart";
import "package:smart_fridge/pages/driverdashboard_page.dart";

import "package:smart_fridge/pages/login_page.dart";
import "package:smart_fridge/pages/qr_page.dart";
import "package:smart_fridge/pages/healthsafety_page.dart";

abstract class Routes {
  // Login & Register pages
  static const login = "/";
  static const register = "/register";

  // General pages
  static const qr = "/qr-page";
  static const health = "/healthsafety-page";

  static const dashboard = "/driverdashboard-page";
}

final Map<String, WidgetBuilder> appRoutes = {
  // Login & Register pages
  Routes.login: (context) => const LoginPage(),
  // TODO: Add registration
  // Routes.register: (context) => const RegistrationPage(),

  // General pages
  Routes.qr: (context) => const QrPage(),

  Routes.health: (context) => const HealthSafetyPage(),

  Routes.dashboard: (context) => const DriverDashboard()
};