import 'package:flutter_test/flutter_test.dart';
import 'package:mealmanagement/core/money/money.dart';

void main() {
  test('format', () {
    expect(Money.format(120814), '1208.14');
    expect(Money.format(-38152), '-381.52');
    expect(Money.format(5), '0.05');
    expect(Money.format(0), '0.00');
  });

  test('বাংলা ডিজিট', () {
    expect(Money.format(120814, banglaDigits: true), '১২০৮.১৪');
    expect(Money.fromBanglaDigits('১৮৪৪'), '1844');
  });

  test('parseToPaisa', () {
    expect(Money.parseToPaisa('1844'), 184400);
    expect(Money.parseToPaisa('১৮৪৪.৫'), 184450);
    expect(Money.parseToPaisa('1,844.25'), 184425);
    expect(Money.parseToPaisa('12.345'), isNull);
    expect(Money.parseToPaisa('abc'), isNull);
    expect(Money.parseToPaisa(''), isNull);
  });

  test('formatRate', () {
    expect(Money.formatRate(63.5862), '63.59');
  });
}
