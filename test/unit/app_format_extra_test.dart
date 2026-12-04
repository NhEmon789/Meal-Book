import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mealmanagement/core/dates/app_dates.dart';
import 'package:mealmanagement/core/format/app_format.dart';

void main() {
  setUpAll(() async => initializeDateFormatting());

  const bn = AppFormat(languageCode: 'bn', banglaDigits: true);
  const bnWest = AppFormat(languageCode: 'bn', banglaDigits: false);
  const en = AppFormat(languageCode: 'en', banglaDigits: false);

  group('digits', () {
    test('toBanglaDigits / toWesternDigits', () {
      expect(toBanglaDigits('2026-11-07'), '২০২৬-১১-০৭');
      expect(toWesternDigits('১২৩৪৫৬৭৮৯০'), '1234567890');
      expect(toWesternDigits('abc'), 'abc');
    });

    test('mixed input is normalised to the chosen style', () {
      expect(bn.digits('12৩'), '১২৩');
      expect(bnWest.digits('12৩'), '123');
    });

    test('integer and number', () {
      expect(bn.integer(31), '৩১');
      expect(en.integer(1234), '1234');
      expect(bn.number(63.5862), '৬৩.৫৯');
      expect(en.number(63.5862), '63.59');
      expect(en.number(7, fractionDigits: 0), '7');
    });
  });

  group('money (integer paisa only)', () {
    test('zero, small and negative', () {
      expect(en.money(0), '৳0.00');
      expect(en.money(5), '৳0.05');
      expect(en.money(99999), '৳999.99');
      expect(en.money(-5), '-৳0.05');
    });

    test('Bangladeshi grouping', () {
      expect(en.money(100000), '৳1,000.00');
      expect(en.money(10000000), '৳1,00,000.00');
      expect(en.money(100000000), '৳10,00,000.00');
    });

    test('symbol and trimZero options', () {
      expect(en.money(184400, symbol: false), '1,844.00');
      expect(en.money(184400, trimZero: true), '৳1,844');
      expect(en.money(184450, trimZero: true), '৳1,844.50');
    });

    test('Bangla digits', () {
      expect(bn.money(184400), '৳১,৮৪৪.০০');
      expect(bn.money(120814), '৳১,২০৮.১৪');
    });
  });

  group('dates', () {
    final d = DateTime(2026, 11, 7); // Saturday

    test('English labels', () {
      expect(en.dayLabel(d), '7 Nov, Saturday');
    });

    test('Bangla labels use the chosen digits', () {
      // the day label uses the short month name (নভে), the month label the full one
      expect(bn.dayLabel(d), contains('নভে'));
      expect(bn.monthYear(d), contains('নভেম্বর'));
      expect(bn.dayLabel(d), startsWith('৭'));
      expect(bnWest.dayLabel(d), startsWith('7'));
      expect(RegExp(r'[০-৯]').hasMatch(bnWest.monthYear(d)), isFalse);
    });
  });

  group('AppDates', () {
    test('ids are locale independent', () {
      expect(AppDates.monthId(DateTime(2026, 1, 5)), '2026-01');
      expect(AppDates.dayId(DateTime(2026, 1, 5, 23, 59)), '2026-01-05');
    });

    test('parse and strict parse', () {
      expect(AppDates.parseDayId('2026-02-28'), DateTime(2026, 2, 28));
      expect(AppDates.parseMonthId('2026-02'), DateTime(2026, 2, 1));
      expect(() => AppDates.parseDayId('2026-13-01'), throwsFormatException);
      expect(() => AppDates.parseDayId('not-a-date'), throwsFormatException);
    });

    test('daysInMonth incl. leap year', () {
      expect(AppDates.daysInMonth(2026, 2), 28);
      expect(AppDates.daysInMonth(2028, 2), 29);
      expect(AppDates.daysInMonth(2026, 11), 30);
      expect(AppDates.daysInMonth(2026, 12), 31);
    });

    test('daysOfMonth', () {
      final days = AppDates.daysOfMonth('2028-02');
      expect(days.length, 29);
      expect(days.first, DateTime(2028, 2, 1));
      expect(days.last, DateTime(2028, 2, 29));
    });

    test('isSameDay and dateOnly', () {
      expect(AppDates.isSameDay(DateTime(2026, 5, 1, 1), DateTime(2026, 5, 1, 23)),
          isTrue);
      expect(AppDates.isSameDay(DateTime(2026, 5, 1), DateTime(2026, 5, 2)),
          isFalse);
      expect(AppDates.dateOnly(DateTime(2026, 5, 1, 13, 30)),
          DateTime(2026, 5, 1));
    });
  });
}
