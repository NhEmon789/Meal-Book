import 'package:intl/intl.dart';

const _bnDigits = '০১২৩৪৫৬৭৮৯';

String toBanglaDigits(String s) =>
    s.replaceAllMapped(RegExp(r'[0-9]'), (m) => _bnDigits[int.parse(m[0]!)]);

String toWesternDigits(String s) =>
    s.replaceAllMapped(RegExp(r'[০-৯]'), (m) => '${_bnDigits.indexOf(m[0]!)}');

/// Bangladeshi grouping: 1,23,456
String _groupBd(int n) {
  final s = n.toString();
  if (s.length <= 3) return s;
  final last3 = s.substring(s.length - 3);
  var rest = s.substring(0, s.length - 3);
  final parts = <String>[];
  while (rest.length > 2) {
    parts.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) parts.insert(0, rest);
  return '${parts.join(',')},$last3';
}

class AppFormat {
  const AppFormat({required this.languageCode, required this.banglaDigits});

  final String languageCode; // 'bn' | 'en'
  final bool banglaDigits;

  /// Forces every digit into the user's chosen style (intl's `bn` output
  /// uses Bangla digits by default, so we normalise).
  String digits(String s) =>
      banglaDigits ? toBanglaDigits(toWesternDigits(s)) : toWesternDigits(s);

  String integer(int n) => digits(n.toString());

  String number(num n, {int fractionDigits = 2}) =>
      digits(n.toStringAsFixed(fractionDigits));

  /// Integer paisa -> "৳১,২০৮.১৪". Never touches double.
  String money(int paisa, {bool symbol = true, bool trimZero = false}) {
    final neg = paisa < 0;
    final abs = paisa.abs();
    final whole = _groupBd(abs ~/ 100);
    final frac = (abs % 100).toString().padLeft(2, '0');
    final body = (trimZero && frac == '00') ? whole : '$whole.$frac';
    return digits('${neg ? '-' : ''}${symbol ? '৳' : ''}$body');
  }

  String date(DateTime d) => digits(DateFormat.yMMMMd(languageCode).format(d));
  String dayLabel(DateTime d) =>
      digits(DateFormat('d MMM, EEEE', languageCode).format(d));
  String monthYear(DateTime d) =>
      digits(DateFormat.yMMMM(languageCode).format(d));
  String time(DateTime d) => digits(DateFormat.jm(languageCode).format(d));
}
