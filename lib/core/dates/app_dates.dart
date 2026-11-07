import 'package:intl/intl.dart';

/// IDs are always Western-digit, locale-independent.
class AppDates {
  AppDates._();

  static final _month = DateFormat('yyyy-MM', 'en');
  static final _day = DateFormat('yyyy-MM-dd', 'en');

  static String monthId(DateTime d) => _month.format(d);
  static String dayId(DateTime d) => _day.format(d);
  static DateTime parseDayId(String id) => _day.parseStrict(id);
  static DateTime parseMonthId(String id) => _month.parseStrict(id);

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
  static int daysInMonth(int year, int month) =>
      DateTime(year, month + 1, 0).day;
  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static List<DateTime> daysOfMonth(String monthId) {
    final first = parseMonthId(monthId);
    final n = daysInMonth(first.year, first.month);
    return List.generate(n, (i) => DateTime(first.year, first.month, i + 1));
  }
}
