/// সব টাকা পয়সায় (int) থাকে। 1 টাকা = 100 পয়সা। double কখনো নয়।
class Money {
  Money._();

  static const _bn = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];

  /// 120814 -> "1208.14" (বা বাংলা ডিজিটে "১২০৮.১৪")
  static String format(int paisa, {bool banglaDigits = false}) {
    final neg = paisa < 0;
    final a = paisa.abs();
    final s =
        '${neg ? '-' : ''}${a ~/ 100}.${(a % 100).toString().padLeft(2, '0')}';
    return banglaDigits ? toBanglaDigits(s) : s;
  }

  /// মিল রেটের জন্য: মোট বাজার / মোট মিল, ২ দশমিকে (শুধু প্রদর্শন)
  static String formatRate(double takaPerMeal, {bool banglaDigits = false}) {
    final s = takaPerMeal.toStringAsFixed(2);
    return banglaDigits ? toBanglaDigits(s) : s;
  }

  /// ইউজারের টাইপ করা "1844", "1844.5", "১৮৪৪.৫০" -> পয়সা। ভুল হলে null।
  static int? parseToPaisa(String input) {
    var t = fromBanglaDigits(input.trim().replaceAll(',', ''));
    if (t.isEmpty) return null;
    final m = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(t);
    if (m == null) return null;
    final taka = int.parse(m.group(1)!);
    final frac = (m.group(2) ?? '').padRight(2, '0');
    return taka * 100 + (frac.isEmpty ? 0 : int.parse(frac));
  }

  static String toBanglaDigits(String s) =>
      s.replaceAllMapped(RegExp(r'\d'), (m) => _bn[int.parse(m.group(0)!)]);

  static String fromBanglaDigits(String s) {
    var out = s;
    for (var i = 0; i < _bn.length; i++) {
      out = out.replaceAll(_bn[i], '$i');
    }
    return out;
  }
}
