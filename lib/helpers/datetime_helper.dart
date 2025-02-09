import "package:intl/intl.dart" show DateFormat;

abstract class DatetimeHelper {
  static final _format = DateFormat("dd/MM/yyyy");

  static DateTime strToDate(String str) => _format.parse(str);
  static String dateToStr(DateTime date) => _format.format(date);
}
