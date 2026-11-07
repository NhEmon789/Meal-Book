import 'package:flutter_test/flutter_test.dart';
import 'package:mealmanagement/core/dates/date_utils.dart';

void main() {
  test('কী ও পার্সিং', () {
    final d = DateTime.utc(2026, 10, 5);
    expect(DateKeys.monthId(d), '2026-10');
    expect(DateKeys.dayKey(d), '2026-10-05');
    expect(DateKeys.parseDay('2026-10-05'), d);
  });

  test('মাসের শুরু, শেষ ও দিন সংখ্যা', () {
    expect(DateKeys.monthStart('2026-10'), DateTime.utc(2026, 10, 1));
    expect(DateKeys.monthEnd('2026-10'), DateTime.utc(2026, 10, 31));
    expect(DateKeys.monthEnd('2026-11'), DateTime.utc(2026, 11, 30));
    expect(DateKeys.monthEnd('2026-12'), DateTime.utc(2026, 12, 31));
    expect(DateKeys.monthEnd('2028-02'), DateTime.utc(2028, 2, 29));
    expect(DateKeys.daysOfMonth('2026-10').length, 31);
  });

  test('parseTimestamp', () {
    expect(DateKeys.parseTimestamp(null), isNull);
    final t = DateTime.utc(2026, 1, 2);
    expect(DateKeys.parseTimestamp(t), t);
    expect(DateKeys.parseTimestamp('2026-01-02T00:00:00.000Z'), t);
  });
}