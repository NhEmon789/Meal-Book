import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mealmanagement/core/utils/duty_utils.dart';
import 'package:mealmanagement/data/models/month_doc.dart';

String two(int n) => n.toString().padLeft(2, '0');

List<String> fmt(List<DutyRange> rs) => [
      for (final r in rs)
        '${r.uid}:${r.from.substring(8)}-${r.to.substring(8)}',
    ];

/// day (1-based) -> owner. Fails the test if two blocks overlap.
List<String?> expand(List<DutyRange> rs, int days) {
  final o = List<String?>.filled(days + 1, null);
  for (final r in rs) {
    final a = int.parse(r.from.substring(8));
    final b = int.parse(r.to.substring(8));
    for (var d = a; d <= b; d++) {
      expect(o[d], isNull, reason: 'day $d is covered twice');
      o[d] = r.uid;
    }
  }
  return o;
}

MonthDoc monthWith(String id, List<DutyRange> rs) => MonthDoc(
      id: id,
      startDate: DateTime.utc(int.parse(id.substring(0, 4)), int.parse(id.substring(5)), 1),
      endDate: DateTime.utc(int.parse(id.substring(0, 4)), int.parse(id.substring(5)), 28),
      dutyBlocks: toBlocks(rs),
    );

/// A fixed 8/8/8/7 layout, so these tests do not depend on how splitDuty
/// decides who gets the extra days.
const base = [
  DutyRange('a', '2026-12-01', '2026-12-08'),
  DutyRange('b', '2026-12-09', '2026-12-16'),
  DutyRange('c', '2026-12-17', '2026-12-24'),
  DutyRange('d', '2026-12-25', '2026-12-31'),
];

void main() {
  group('splitDuty', () {
    test('31 days / 4 people = 7, 8, 8, 8 (later people get the extra days)', () {
      final r = splitDuty(monthId: '2026-12', uids: ['a', 'b', 'c', 'd']);
      expect(fmt(r), ['a:01-07', 'b:08-15', 'c:16-23', 'd:24-31']);
      expect(r.map((x) => x.days).toList(), [7, 8, 8, 8]);
    });

    test('31 days / 5 people: the LAST person gets the extra day', () {
      final r = splitDuty(monthId: '2026-12', uids: ['a', 'b', 'c', 'd', 'e']);
      expect(r.map((x) => x.days).toList(), [6, 6, 6, 6, 7]);
    });

    test('30 days / 5 people = 6 each', () {
      final r = splitDuty(monthId: '2026-11', uids: ['a', 'b', 'c', 'd', 'e']);
      expect(r.map((x) => x.days).toList(), [6, 6, 6, 6, 6]);
    });

    test('leap February / 3 people = 9, 10, 10', () {
      final r = splitDuty(monthId: '2028-02', uids: ['a', 'b', 'c']);
      expect(r.map((x) => x.days).toList(), [9, 10, 10]);
      expect(r.last.to, '2028-02-29');
    });

    test('one person gets the whole month, nobody gets nothing', () {
      expect(fmt(splitDuty(monthId: '2026-11', uids: ['a'])), ['a:01-30']);
      expect(splitDuty(monthId: '2026-11', uids: const []), isEmpty);
    });

    test('more people than days: blocks with 0 days are skipped', () {
      final uids = [for (var i = 0; i < 35; i++) 'u$i'];
      final r = splitDuty(monthId: '2026-02', uids: uids);
      expect(r.length, 28);
      expect(r.every((x) => x.days == 1), isTrue);
    });

    test('re-split from a date keeps the earlier blocks', () {
      final r = splitDuty(
        monthId: '2026-12',
        uids: ['a', 'b', 'c'],
        fromDay: '2026-12-17',
        existing: base,
      );
      expect(fmt(r),
          ['a:01-08', 'b:09-16', 'a:17-21', 'b:22-26', 'c:27-31']);
    });

    test('re-split cuts a block that crosses the start date', () {
      final r = splitDuty(
        monthId: '2026-12',
        uids: ['x', 'y'],
        fromDay: '2026-12-11',
        existing: const [
          DutyRange('a', '2026-12-01', '2026-12-20'),
          DutyRange('b', '2026-12-21', '2026-12-31'),
        ],
      );
      expect(fmt(r), ['a:01-10', 'x:11-20', 'y:21-31']);
    });

    test('random months: covers every day once, fair to within one day', () {
      final rnd = Random(7);
      const months = ['2026-02', '2028-02', '2026-04', '2026-11', '2026-12'];
      for (var i = 0; i < 200; i++) {
        final id = months[rnd.nextInt(months.length)];
        final last = DateTime.utc(int.parse(id.substring(0, 4)),
                int.parse(id.substring(5)) + 1, 0)
            .day;
        final n = 1 + rnd.nextInt(8);
        final r = splitDuty(monthId: id, uids: [for (var k = 0; k < n; k++) 'u$k']);
        final o = expand(r, last);
        for (var d = 1; d <= last; d++) {
          expect(o[d], isNotNull, reason: '$id day $d has no owner');
        }
        final sizes = r.map((x) => x.days).toList();
        expect(sizes.reduce(max) - sizes.reduce(min) <= 1, isTrue,
            reason: '$id with $n people: $sizes');
        expect(r.first.from, '$id-01');
        expect(r.last.to, '$id-${two(last)}');
      }
    });
  });

  group('assignRange', () {

    test('a short block inside another splits it in two', () {
      final r = assignRange(
        monthId: '2026-12', existing: base, from: '2026-12-10', to: '2026-12-12', uid: 'e');
      expect(fmt(r), [
        'a:01-08', 'b:09-09', 'e:10-12', 'b:13-16', 'c:17-24', 'd:25-31',
      ]);
    });

    test('from/to in the wrong order gives the same result', () {
      final a = assignRange(
        monthId: '2026-12', existing: base, from: '2026-12-10', to: '2026-12-12', uid: 'e');
      final b = assignRange(
        monthId: '2026-12', existing: base, from: '2026-12-12', to: '2026-12-10', uid: 'e');
      expect(fmt(b), fmt(a));
    });

    test('whole month becomes one block', () {
      final r = assignRange(
        monthId: '2026-12', existing: base, from: '2026-12-01', to: '2026-12-31', uid: 'z');
      expect(fmt(r), ['z:01-31']);
    });

    test('assigning the same owner changes nothing', () {
      final r = assignRange(
        monthId: '2026-12', existing: base, from: '2026-12-09', to: '2026-12-16', uid: 'b');
      expect(fmt(r), fmt(base));
    });

    test('a range crossing blocks trims the neighbours and merges', () {
      final r = assignRange(
        monthId: '2026-12', existing: base, from: '2026-12-05', to: '2026-12-20', uid: 'b');
      expect(fmt(r), ['a:01-04', 'b:05-20', 'c:21-24', 'd:25-31']);
    });

    test('uid null clears the days', () {
      final r = assignRange(
        monthId: '2026-12', existing: base, from: '2026-12-10', to: '2026-12-12', uid: null);
      expect(fmt(r), ['a:01-08', 'b:09-09', 'b:13-16', 'c:17-24', 'd:25-31']);
    });

    test('random edits never overlap, never leave a gap, always merge', () {
      final rnd = Random(11);
      final owners = ['a', 'b', 'c', 'd', 'e'];
      for (var i = 0; i < 300; i++) {
        final from = 1 + rnd.nextInt(31);
        final to = 1 + rnd.nextInt(31);
        final uid = owners[rnd.nextInt(owners.length)];
        final r = assignRange(
          monthId: '2026-12',
          existing: base,
          from: '2026-12-${two(from)}',
          to: '2026-12-${two(to)}',
          uid: uid,
        );
        final o = expand(r, 31);
        final lo = min(from, to), hi = max(from, to);
        final before = expand(base, 31);
        for (var d = 1; d <= 31; d++) {
          expect(o[d], (d >= lo && d <= hi) ? uid : before[d],
              reason: 'day $d, edit $from-$to -> $uid');
        }
        for (var k = 1; k < r.length; k++) {
          final touching = int.parse(r[k].from.substring(8)) ==
              int.parse(r[k - 1].to.substring(8)) + 1;
          expect(touching && r[k].uid == r[k - 1].uid, isFalse,
              reason: 'unmerged neighbours');
        }
      }
    });
  });

  group('dutyUidFor / dutyRanges / toBlocks', () {
    final ranges = base;
    final month = monthWith('2026-12', ranges);

    test('finds the owner including both edges', () {
      expect(dutyUidFor(month, '2026-12-01'), 'a');
      expect(dutyUidFor(month, '2026-12-08'), 'a');
      expect(dutyUidFor(month, '2026-12-09'), 'b');
      expect(dutyUidFor(month, '2026-12-31'), 'd');
    });

    test('null when no block covers the day', () {
      expect(dutyUidFor(month, '2027-01-01'), isNull);
      expect(dutyUidFor(monthWith('2026-12', const []), '2026-12-05'), isNull);
    });

    test('toBlocks -> dutyRanges is a lossless round trip', () {
      expect(fmt(dutyRanges(month)), fmt(ranges));
      final raw = dutyRanges(month).map((r) => '${r.uid}|${r.from}|${r.to}');
      expect(raw.first, 'a|2026-12-01|2026-12-08');
    });
  });
}
