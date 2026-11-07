/// মাস/দিনের কী ("yyyy-MM", "yyyy-MM-dd") ও তারিখ হেল্পার। শুধু UTC, শুধু তারিখ।
class DateKeys {
  DateKeys._();

  static String _p2(int n) => n.toString().padLeft(2, '0');

  /// 2026-10-15 -> "2026-10"
  static String monthId(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${_p2(d.month)}';

  /// 2026-10-05 -> "2026-10-05"
  static String dayKey(DateTime d) => '${monthId(d)}-${_p2(d.day)}';

  /// "2026-10-05" -> DateTime.utc(2026, 10, 5)
  static DateTime parseDay(String key) {
    final p = key.split('-');
    return DateTime.utc(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
  }

  /// "2026-10" -> ১ তারিখ
  static DateTime monthStart(String monthId) {
    final p = monthId.split('-');
    return DateTime.utc(int.parse(p[0]), int.parse(p[1]), 1);
  }

  /// "2026-10" -> ৩১ তারিখ
  static DateTime monthEnd(String monthId) {
    final p = monthId.split('-');
    return DateTime.utc(int.parse(p[0]), int.parse(p[1]) + 1, 0);
  }

  /// মাসের সব দিন
  static List<DateTime> daysOfMonth(String monthId) {
    final s = monthStart(monthId);
    final e = monthEnd(monthId);
    return [
      for (var i = 0; i <= e.difference(s).inDays; i++)
        s.add(Duration(days: i)),
    ];
  }

  /// DateTime, ISO স্ট্রিং, বা Firestore Timestamp (toDate() আছে এমন কিছু) -> DateTime
  /// cloud_firestore import ছাড়াই কাজ করে, তাই মডেল Firebase ছাড়া টেস্ট করা যায়।
  static DateTime? parseTimestamp(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    if (v is String) return DateTime.parse(v);
    return (v as dynamic).toDate() as DateTime;
  }
}
