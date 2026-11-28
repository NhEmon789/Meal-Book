import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mealmanagement/data/models/bazar_entry.dart';
import 'package:mealmanagement/data/models/meal_day.dart';
import 'package:mealmanagement/features/summary/month_summary.dart';

BazarEntry bz(String id, String buyer, int paisa,
    {bool deleted = false, String date = '2026-11-01'}) {
  final e = BazarEntry(
    id: id,
    date: date,
    buyerUid: buyer,
    amountPaisa: paisa,
    items: '',
    createdBy: buyer,
    createdAt: DateTime(2026, 11, 1),
  );
  return deleted ? e.copyWith(deleted: true) : e;
}

MealDay day(String date, Map<String, MealEntry> entries) =>
    MealDay(date: date, entries: entries);

const sifat = 'sifat', emon = 'emon', shakil = 'shakil';
const bayezid = 'bayezid', ariful = 'ariful';
const people = [sifat, emon, shakil, bayezid, ariful];

int cost(MonthSummary s, String u) => s.of(u)!.costPaisa;
int net(MonthSummary s, String u) => s.of(u)!.net;
List<String> lines(MonthSummary s) =>
    [for (final t in s.transfers) '${t.fromUid}>${t.toUid}:${t.amountPaisa}'];

void main() {
  group('Excel fixture 1 (1844 taka, 29 meals)', () {
    // 10 / 6 / 10 / 3 meals, written with guests to cover lg/dg too.
    final s = computeSummary(
      participants: people,
      days: [
        day('2026-11-01', {
          sifat: const MealEntry(l: 1, lg: 4, d: 1, dg: 4), // 10
          emon: const MealEntry(l: 1, lg: 2, d: 1, dg: 2), // 6
          shakil: const MealEntry(l: 1, lg: 4, d: 1, dg: 4), // 10
          bayezid: const MealEntry(l: 1, lg: 1, d: 1), // 3
        }),
      ],
      bazar: [bz('b1', sifat, 184400)],
    );

    test('totals and rate', () {
      expect(s.totalMeals, 29);
      expect(s.totalBazarPaisa, 184400);
      expect(s.rateTaka, closeTo(63.5862, 0.0001));
    });

    test('member meals', () {
      expect(s.of(sifat)!.meals, 10);
      expect(s.of(emon)!.meals, 6);
      expect(s.of(shakil)!.meals, 10);
      expect(s.of(bayezid)!.meals, 3);
      expect(s.of(ariful)!.meals, 0);
    });

    test('largest-remainder costs add up exactly', () {
      expect(cost(s, sifat), 63586);
      expect(cost(s, emon), 38152); // rounded up
      expect(cost(s, shakil), 63586);
      expect(cost(s, bayezid), 19076); // rounded up
      expect(cost(s, ariful), 0);
      expect(s.members.fold<int>(0, (a, m) => a + m.costPaisa), 184400);
    });

    test('net matches the Excel sheet', () {
      expect(net(s, sifat), 120814); // +1208.14
      expect(net(s, emon), -38152); // -381.52
      expect(net(s, shakil), -63586); // -635.86
      expect(net(s, bayezid), -19076); // -190.76
      expect(net(s, ariful), 0);
    });

    test('minimum transfers: largest payer first', () {
      expect(lines(s), [
        'shakil>sifat:63586',
        'emon>sifat:38152',
        'bayezid>sifat:19076',
      ]);
    });
  });

  group('Excel fixture 2 (3614 taka, 50 meals, two buyers)', () {
    final s = computeSummary(
      participants: people,
      days: [
        day('2026-11-01', {
          sifat: const MealEntry(l: 1, lg: 6, d: 1, dg: 6), // 14
          emon: const MealEntry(l: 1, lg: 4, d: 1, dg: 5), // 11
          shakil: const MealEntry(l: 1, lg: 7, d: 1, dg: 7), // 16
          bayezid: const MealEntry(l: 1, lg: 3, d: 1, dg: 4), // 9
        }),
      ],
      bazar: [
        bz('b1', sifat, 137400),
        bz('b2', sifat, 100000),
        bz('b3', emon, 124000),
      ],
    );

    test('rate is exactly 72.28', () {
      expect(s.totalMeals, 50);
      expect(s.totalBazarPaisa, 361400);
      expect(s.rateTaka, closeTo(72.28, 1e-9));
    });

    test('costs and net equal the Excel Cost / Due rows', () {
      expect(cost(s, sifat), 101192); // 1011.92
      expect(cost(s, emon), 79508); // 795.08
      expect(cost(s, shakil), 115648); // 1156.48
      expect(cost(s, bayezid), 65052); // 650.52
      expect(net(s, sifat), 136208); // 1362.08
      expect(net(s, emon), 44492); // 444.92
      expect(net(s, shakil), -115648);
      expect(net(s, bayezid), -65052);
    });

    test('greedy settlement', () {
      expect(lines(s), [
        'shakil>sifat:115648',
        'bayezid>sifat:20560',
        'bayezid>emon:44492',
      ]);
    });
  });

  group('edge cases', () {
    test('no meals: rate 0, nobody owes anything', () {
      final s = computeSummary(
        participants: people,
        days: const [],
        bazar: [bz('b', sifat, 5000)],
      );
      expect(s.totalMeals, 0);
      expect(s.rateTaka, 0);
      expect(s.members.every((m) => m.costPaisa == 0), isTrue);
      expect(s.transfers, isEmpty);
    });

    test('no bazar: everyone is square', () {
      final s = computeSummary(
        participants: const [sifat, emon],
        days: [
          day('2026-11-01', {sifat: const MealEntry(l: 1), emon: const MealEntry(d: 1)}),
        ],
        bazar: const [],
      );
      expect(s.totalBazarPaisa, 0);
      expect(s.members.every((m) => m.net == 0), isTrue);
      expect(s.transfers, isEmpty);
    });

    test('deleted bazar entries are ignored', () {
      final s = computeSummary(
        participants: const [sifat],
        days: [day('2026-11-01', {sifat: const MealEntry(l: 1)})],
        bazar: [bz('a', sifat, 1000), bz('b', sifat, 99999, deleted: true)],
      );
      expect(s.totalBazarPaisa, 1000);
      expect(s.of(sifat)!.spentPaisa, 1000);
    });

    test('rounding tie goes to the first participant', () {
      final s = computeSummary(
        participants: const ['a', 'b', 'c'],
        days: [
          day('2026-11-01', {
            'a': const MealEntry(l: 1),
            'b': const MealEntry(l: 1),
            'c': const MealEntry(l: 1),
          }),
        ],
        bazar: [bz('x', 'a', 100)],
      );
      expect([cost(s, 'a'), cost(s, 'b'), cost(s, 'c')], [34, 33, 33]);
    });

    test('meal entries of non-participants are ignored', () {
      final s = computeSummary(
        participants: const [sifat],
        days: [
          day('2026-11-01', {
            sifat: const MealEntry(l: 1),
            'ghost': const MealEntry(l: 1, d: 1),
          }),
        ],
        bazar: const [],
      );
      expect(s.totalMeals, 1);
      expect(s.of('ghost'), isNull);
    });

    test('a buyer who is not a participant still appears', () {
      final s = computeSummary(
        participants: const [sifat],
        days: [day('2026-11-01', {sifat: const MealEntry(l: 1, d: 1)})],
        bazar: [bz('a', 'guest_buyer', 5000)],
      );
      expect(s.members.map((m) => m.uid), [sifat, 'guest_buyer']);
      expect(cost(s, sifat), 5000);
      expect(net(s, 'guest_buyer'), 5000);
      expect(net(s, sifat), -5000);
    });

    test('meals add up across several days', () {
      final s = computeSummary(
        participants: const [sifat],
        days: [
          day('2026-11-01', {sifat: const MealEntry(l: 1, d: 1)}),
          day('2026-11-02', {sifat: const MealEntry(l: 1, lg: 1)}),
          day('2026-11-03', {sifat: const MealEntry(d: 1, dg: 2)}),
        ],
        bazar: const [],
      );
      expect(s.of(sifat)!.meals, 2 + 2 + 3);
    });
  });

  test('random months: costs sum to bazar, nets and transfers balance', () {
    final rnd = Random(42);
    for (var i = 0; i < 300; i++) {
      final n = 1 + rnd.nextInt(8);
      final parts = [for (var k = 0; k < n; k++) 'u$k'];
      final entries = {
        for (final u in parts)
          u: MealEntry(
            l: rnd.nextInt(2),
            lg: rnd.nextInt(3),
            d: rnd.nextInt(2),
            dg: rnd.nextInt(3),
          ),
      };
      final nb = rnd.nextInt(5);
      final bazar = [
        for (var k = 0; k < nb; k++)
          bz('b$k', parts[rnd.nextInt(n)], 1 + rnd.nextInt(500000)),
      ];
      final s = computeSummary(
        participants: parts,
        days: [day('2026-11-01', entries)],
        bazar: bazar,
      );
      if (s.totalMeals == 0) continue;

      expect(s.members.fold<int>(0, (a, m) => a + m.costPaisa),
          s.totalBazarPaisa,
          reason: 'run $i');
      expect(s.members.fold<int>(0, (a, m) => a + m.net), 0, reason: 'run $i');

      final bal = {for (final m in s.members) m.uid: m.net};
      for (final t in s.transfers) {
        bal[t.fromUid] = bal[t.fromUid]! + t.amountPaisa;
        bal[t.toUid] = bal[t.toUid]! - t.amountPaisa;
      }
      expect(bal.values.every((v) => v == 0), isTrue, reason: 'run $i');
      expect(s.transfers.length <= s.members.length - 1 || s.members.length == 1,
          isTrue,
          reason: 'run $i');
    }
  });
}
