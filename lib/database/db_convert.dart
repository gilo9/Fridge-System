import "package:intl/intl.dart";
import "package:mysql_client/mysql_client.dart";

// Used to get values from sql to flutter types
abstract class DbConvert {
  static String getStr(ResultSetRow value, String attr) =>
      value.colByName(attr)!;

  static int getInt(ResultSetRow value, String attr) =>
      int.parse(value.colByName(attr)!);

  static int? getNullableInt(ResultSetRow value, String attr) {
    final dbValue = value.colByName(attr);
    return dbValue == null ? null : int.parse(dbValue);
  }

  // In SQL: Booleans are represented as "1" for TRUE or "0" for FALSE
  static bool getBool(ResultSetRow value, String attr) =>
      getStr(value, attr) == "1";

  static DateTime getDate(ResultSetRow value, String attr) =>
      DateTime.parse(value.colByName(attr)!);

  static DateTime? getNullableDate(ResultSetRow value, String attr) {
    final dbValue = value.colByName(attr);
    return dbValue == null ? null : DateTime.parse(dbValue);
  }

  static String getStrDateTime(DateTime date) =>
      DateFormat("yyyy-MM-dd HH:mm:ss").format(date);

  static String getStrDate(DateTime date) =>
      DateFormat("yyyy-MM-dd").format(date);

  static String? getStrNullableDate(DateTime? date) =>
      date == null ? null : DateFormat("yyyy-MM-dd").format(date);
}
