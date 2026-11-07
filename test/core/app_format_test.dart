import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mealmanagement/core/dates/app_dates.dart';
import 'package:mealmanagement/core/format/app_format.dart';

void main() {
  setUpAll(() async => initializeDateFormatting());

  const bn = AppFormat(languageCode: 'bn', banglaDigits: true);
  const en = AppFormat(languageCode: 'bn', banglaDigits: false);

  test('money in Bangla digits', () => expect(bn.money(120814), '৳১,২০৮.১৪'));
  test('money in Western digits', () => expect(en.money(120814), '৳1,208.14'));
  test('negative money', () => expect(en.money(-38152), '-৳381.52'));
  test('lakh grouping', () => expect(en.money(123456700), '৳12,34,567.00'));
  test('trimZero', () => expect(en.money(184400, trimZero: true), '৳1,844'));
  test('western digits option wins over intl bn digits', () {
    final s = en.monthYear(DateTime(2026, 11, 6));
    expect(RegExp(r'[০-৯]').hasMatch(s), isFalse);
  });
  test('ids are locale independent', () {
    expect(AppDates.monthId(DateTime(2026, 11, 6)), '2026-11');
    expect(AppDates.dayId(DateTime(2026, 11, 6)), '2026-11-06');
    expect(AppDates.daysOfMonth('2026-11').length, 30);
  });
}
