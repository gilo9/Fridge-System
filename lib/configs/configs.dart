import "dart:convert";

import "package:flutter/services.dart";

class Config {
  Config({required this.databaseIp});

  final String databaseIp;

  factory Config.fromJson(Map<String, dynamic> json) =>
      Config(databaseIp: json["databaseIp"]);
}

class Configs {
  static late final Config config;

  static Future<bool> _tryLoad(String? file) async {
    if (file == null) {
      config = Config(databaseIp: "");
      return true;
    }

    try {
      final String jsonString = await rootBundle.loadString(file);
      final Map<String, dynamic> jsonMap = jsonDecode(jsonString);
      config = Config.fromJson(jsonMap);
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<void> load() async {
    bool success = await _tryLoad("config/config.json");
    if (!success) success = await _tryLoad("config/config.template.json");
    if (!success) await _tryLoad(null);
  }
}
