import "package:flutter/material.dart";

import "package:smart_fridge/application.dart";
import "package:smart_fridge/configs/configs.dart";

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Configs.load();
  return runApp(Application());
}
