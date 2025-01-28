import "package:mysql_client/mysql_client.dart";

// Used to get values from sql to flutter types
abstract class DbConvert {
  static String getStr(ResultSetRow value, String attr) =>
      value.colByName(attr)!;

  static int getInt(ResultSetRow value, String attr) =>
      int.parse(getStr(value, attr));

  static DateTime getDate(ResultSetRow value, String attr) =>
      DateTime.parse(getStr(value, attr));
}