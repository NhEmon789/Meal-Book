import 'package:flutter_test/flutter_test.dart';
import 'package:mealmanagement/core/utils/amount_parser.dart';

void main() {
  group('parseTakaToPaisa', () {
    test('whole and decimal amounts', () {
      expect(parseTakaToPaisa('100'), 10000);
      expect(parseTakaToPaisa('1234.5'), 123450);
      expect(parseTakaToPaisa('1234.50'), 123450);
      expect(parseTakaToPaisa('0.05'), 5);
      expect(parseTakaToPaisa('0.5'), 50);
    });

    test('Bangla digits, commas, taka sign and spaces', () {
      expect(parseTakaToPaisa('১,২৩৪.৫০'), 123450);
      expect(parseTakaToPaisa('৳ 50'), 5000);
      expect(parseTakaToPaisa('  ৳১২০০  '), 120000);
      expect(parseTakaToPaisa('1,23,456'), 12345600);
    });

    test('rejects empty, zero, text, negatives and 3 decimals', () {
      expect(parseTakaToPaisa(''), isNull);
      expect(parseTakaToPaisa('   '), isNull);
      expect(parseTakaToPaisa('0'), isNull);
      expect(parseTakaToPaisa('0.00'), isNull);
      expect(parseTakaToPaisa('abc'), isNull);
      expect(parseTakaToPaisa('-50'), isNull);
      expect(parseTakaToPaisa('12.345'), isNull);
      expect(parseTakaToPaisa('.5'), isNull);
      expect(parseTakaToPaisa('1.2.3'), isNull);
    });
  });

  group('paisaToPlain', () {
    test('formats for the edit field', () {
      expect(paisaToPlain(123450), '1234.50');
      expect(paisaToPlain(120000), '1200');
      expect(paisaToPlain(5), '0.05');
      expect(paisaToPlain(100), '1');
    });

    test('round trip with parseTakaToPaisa', () {
      for (final p in [1, 5, 99, 100, 101, 123456, 184400, 99999999]) {
        expect(parseTakaToPaisa(paisaToPlain(p)), p);
      }
    });
  });
}
