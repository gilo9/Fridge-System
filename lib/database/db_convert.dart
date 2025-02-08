import "package:mysql_client/mysql_client.dart";

// Used to get values from sql to flutter types
abstract class DbConvert {
  static String getStr(ResultSetRow value, String attr) =>
      value.colByName(attr)!;

  static int getInt(ResultSetRow value, String attr) =>
      int.parse(value.colByName(attr)!);

  static int? getNullableInt(ResultSetRow value, String attr) =>
      int.tryParse(value.colByName(attr) ?? "");

  // In SQL: Booleans are represented as "1" for TRUE or "0" for FALSE
  static bool getBool(ResultSetRow value, String attr) =>
      getStr(value, attr) == "1";

  static DateTime getDate(ResultSetRow value, String attr) =>
      DateTime.parse(value.colByName(attr)!);
}
