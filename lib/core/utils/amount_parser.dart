import '../format/app_format.dart';

/// "১,২৩৪.৫" বা "1234.50" -> পয়সা। ভুল বা ০ হলে null।
int? parseTakaToPaisa(String input) {
  final s = toWesternDigits(
    input,
  ).replaceAll(',', '').replaceAll('৳', '').trim();
  final m = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(s);
  if (m == null) return null;
  final whole = int.parse(m[1]!);
  final frac = int.parse((m[2] ?? '').padRight(2, '0'));
  final paisa = whole * 100 + frac;
  return paisa > 0 ? paisa : null;
}

/// পয়সা -> এডিট ফিল্ডের জন্য "1234" বা "1234.50"
String paisaToPlain(int paisa) {
  final frac = paisa % 100;
  return frac == 0
      ? '${paisa ~/ 100}'
      : '${paisa ~/ 100}.${frac.toString().padLeft(2, '0')}';
}
