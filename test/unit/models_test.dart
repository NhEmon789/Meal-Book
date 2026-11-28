import 'package:flutter_test/flutter_test.dart';
import 'package:mealmanagement/core/utils/duty_utils.dart';
import 'package:mealmanagement/data/models/bazar_entry.dart';
import 'package:mealmanagement/data/models/meal_day.dart';
import 'package:mealmanagement/data/models/member.dart';
import 'package:mealmanagement/data/models/month_doc.dart';

void main() {
  group('MealEntry', () {
    test('total counts ticks and guests of both meals', () {
      expect(const MealEntry().total, 0);
      expect(const MealEntry(l: 1, d: 1).total, 2);
      expect(const MealEntry(l: 1, lg: 2, d: 1, dg: 3).total, 7);
    });

    test('copyWith changes only what is given', () {
      const e = MealEntry(l: 1, lg: 2, d: 0, dg: 3);
      final f = e.copyWith(d: 1);
      expect([f.l, f.lg, f.d, f.dg], [1, 2, 1, 3]);
      expect([e.l, e.lg, e.d, e.dg], [1, 2, 0, 3]);
    });

    test('toMap / fromMap round trip and tolerant parsing', () {
      const e = MealEntry(l: 1, lg: 2, d: 1, dg: 4);
      final back = MealEntry.fromMap(e.toMap());
      expect([back.l, back.lg, back.d, back.dg], [1, 2, 1, 4]);

      final odd = MealEntry.fromMap({'l': 1.0, 'lg': null});
      expect([odd.l, odd.lg, odd.d, odd.dg], [1, 0, 0, 0]);
    });
  });

  group('MealDay', () {
    test('totalMeals sums every member', () {
      const day = MealDay(date: '2026-11-01', entries: {
        'a': MealEntry(l: 1, d: 1),
        'b': MealEntry(l: 1, lg: 2),
      });
      expect(day.totalMeals, 5);
      expect(const MealDay(date: '2026-11-02').totalMeals, 0);
    });

    test('fromMap / toMap round trip', () {
      final day = MealDay.fromMap('2026-11-01', {
        'entries': {
          'u1': {'l': 1, 'lg': 2, 'd': 0, 'dg': 0},
          'u2': {'l': 0, 'lg': 0, 'd': 1, 'dg': 1},
        },
        'lastHistoryId': 'h9',
      });
      expect(day.date, '2026-11-01');
      expect(day.entries['u1']!.lg, 2);
      expect(day.entries['u2']!.total, 2);
      expect(day.lastHistoryId, 'h9');
      expect(day.toMap()['lastHistoryId'], 'h9');
      expect((day.toMap()['entries'] as Map).keys, ['u1', 'u2']);
    });

    test('a day with no entries parses', () {
      expect(MealDay.fromMap('2026-11-03', {}).entries, isEmpty);
    });
  });

  group('MonthDoc', () {
    final doc = MonthDoc(
      id: '2026-11',
      startDate: DateTime.utc(2026, 11, 1),
      endDate: DateTime.utc(2026, 11, 30),
      participantUids: const ['a', 'b'],
      dutyBlocks: toBlocks(splitDuty(monthId: '2026-11', uids: ['a', 'b'])),
      extraCharges: const {'a': 5000},
    );

    test('defaults to open', () {
      expect(doc.status, MonthStatus.open);
      expect(doc.isOpen, isTrue);
    });

    test('round trip through toMap / fromMap', () {
      final map = doc.toMap();
      expect(map['status'], 'open');
      expect(map['startDate'], '2026-11-01');
      expect(map['endDate'], '2026-11-30');
      final back = MonthDoc.fromMap('2026-11', map);
      expect(back.participantUids, ['a', 'b']);
      expect(back.extraCharges, {'a': 5000});
      expect(back.startDate.day, 1);
      expect(back.endDate.day, 30);
      expect(dutyRanges(back).map((r) => '${r.uid}:${r.days}').toList(),
          ['a:15', 'b:15']);
    });

    test('copyWith settles without touching the rest', () {
      final s = doc.copyWith(status: MonthStatus.settled);
      expect(s.isOpen, isFalse);
      expect(s.participantUids, doc.participantUids);
      expect(MonthDoc.fromMap('x', s.toMap()).status, MonthStatus.settled);
    });
  });

  group('Member', () {
    test('fromMap defaults', () {
      final m = Member.fromMap('u1', {});
      expect(m.uid, 'u1');
      expect(m.name, '');
      expect(m.isActive, isTrue);
    });

    test('copyWith keeps the uid and flips isActive', () {
      const m = Member(uid: 'u1', name: 'Sifat');
      final off = m.copyWith(isActive: false);
      expect(off.uid, 'u1');
      expect(off.name, 'Sifat');
      expect(off.isActive, isFalse);
    });
  });

  test('BazarEntry.copyWith(deleted) is a soft delete', () {
    final e = BazarEntry(
      id: 'b1',
      date: '2026-11-01',
      buyerUid: 'a',
      amountPaisa: 100,
      items: 'rice',
      createdBy: 'a',
      createdAt: DateTime(2026, 11, 1),
    );
    expect(e.deleted, isFalse);
    final d = e.copyWith(deleted: true);
    expect(d.deleted, isTrue);
    expect(d.amountPaisa, 100);
    expect(e.deleted, isFalse);
  });
}
