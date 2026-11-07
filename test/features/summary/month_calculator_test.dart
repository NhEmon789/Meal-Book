import 'package:flutter_test/flutter_test.dart';
import 'package:mealmanagement/features/summary/month_calculator.dart';

// প্যাকেজের নাম আপনার pubspec.yaml-এর `name:` অনুযায়ী বদলে নিন।

void main() {
  const calc = MonthCalculator();

  // মিল সহজে বানানোর হেল্পার: প্রতিদিন দুপুর+রাত = ২ মিল
  Map<String, Map<String, MealEntry>> daysWith(
    Map<String, int> mealsPerMember,
  ) {
    // প্রতি সদস্যের মিল সংখ্যাকে আলাদা আলাদা দিনে ভেঙে দিচ্ছি
    final days = <String, Map<String, MealEntry>>{};
    var dayNo = 1;
    mealsPerMember.forEach((uid, count) {
      var left = count;
      while (left > 0) {
        final key = '2026-10-${dayNo.toString().padLeft(2, '0')}';
        final e = left >= 2
            ? const MealEntry(l: 1, d: 1)
            : const MealEntry(l: 1);
        days.putIfAbsent(key, () => {})[uid] = e;
        left -= e.total;
        dayNo++;
      }
    });
    return days;
  }

  test('Excel ফিক্সচার: মোট বাজার 1844, মিল 29', () {
    final r = calc.calculate(
      participantUids: ['sifat', 'emon', 'shakil', 'bayezid', 'ariful'],
      days: daysWith({'sifat': 10, 'emon': 6, 'shakil': 10, 'bayezid': 3}),
      bazar: [const BazarLine(buyerUid: 'sifat', amountPaisa: 184400)],
    );

    expect(r.totalMeals, 29);
    expect(r.totalBazarPaisa, 184400);
    expect(r.mealRateTaka.toStringAsFixed(4), '63.5862');

    expect(r.of('sifat')!.netPaisa, 120814); // +1208.14
    expect(r.of('emon')!.netPaisa, -38152); // -381.52
    expect(r.of('shakil')!.netPaisa, -63586); // -635.86
    expect(r.of('bayezid')!.netPaisa, -19076); // -190.76

    final ariful = r.of('ariful')!;
    expect(ariful.meals, 0);
    expect(ariful.spentPaisa, 0);
    expect(ariful.netPaisa, 0);
  });

  test('সব খরচের যোগফল ঠিক totalBazar-এর সমান', () {
    final r = calc.calculate(
      participantUids: ['a', 'b', 'c'],
      days: daysWith({'a': 7, 'b': 7, 'c': 7}),
      bazar: [const BazarLine(buyerUid: 'a', amountPaisa: 100000)],
    );
    final sum = r.members.fold<int>(0, (s, m) => s + m.costPaisa);
    expect(sum, 100000);
  });

  test('শূন্য মিলের মাসে রেট 0, খরচ 0, settlement খালি', () {
    final r = calc.calculate(
      participantUids: ['a', 'b'],
      days: {},
      bazar: [const BazarLine(buyerUid: 'a', amountPaisa: 5000)],
    );
    expect(r.totalMeals, 0);
    expect(r.mealRateTaka, 0);
    expect(r.members.every((m) => m.costPaisa == 0), isTrue);
    expect(r.transfers, isEmpty);
  });

  test('গেস্ট মিল হোস্টের মিলে যোগ হয়', () {
    final r = calc.calculate(
      participantUids: ['a', 'b'],
      days: {
        '2026-10-01': {
          'a': const MealEntry(l: 1, lg: 2, d: 1, dg: 1), // 5
          'b': const MealEntry(l: 1), // 1
        },
      },
      bazar: [const BazarLine(buyerUid: 'b', amountPaisa: 6000)],
    );
    expect(r.of('a')!.meals, 5);
    expect(r.totalMeals, 6);
    expect(r.of('a')!.costPaisa, 5000);
    expect(r.of('b')!.costPaisa, 1000);
  });

  test('মুছে ফেলা (deleted) বাজার হিসাবে ধরা হয় না', () {
    final r = calc.calculate(
      participantUids: ['a'],
      days: {
        '2026-10-01': {'a': const MealEntry(l: 1)},
      },
      bazar: [
        const BazarLine(buyerUid: 'a', amountPaisa: 1000),
        const BazarLine(buyerUid: 'a', amountPaisa: 9999, deleted: true),
      ],
    );
    expect(r.totalBazarPaisa, 1000);
  });

  test('rounding: 1 পয়সা বাকি থাকলে সঠিকভাবে বণ্টন', () {
    // 100 পয়সা ÷ 3 মিল -> 34, 33, 33 (বা অনুরূপ), যোগফল ঠিক 100
    final r = calc.calculate(
      participantUids: ['a', 'b', 'c'],
      days: {
        '2026-10-01': {
          'a': const MealEntry(l: 1),
          'b': const MealEntry(l: 1),
          'c': const MealEntry(l: 1),
        },
      },
      bazar: [const BazarLine(buyerUid: 'a', amountPaisa: 100)],
    );
    expect(r.members.fold<int>(0, (s, m) => s + m.costPaisa), 100);
  });

  group('settlement', () {
    test('ফিক্সচারের লেনদেন: সবাই Sifat-কে দেবে', () {
      final r = calc.calculate(
        participantUids: ['sifat', 'emon', 'shakil', 'bayezid'],
        days: daysWith({'sifat': 10, 'emon': 6, 'shakil': 10, 'bayezid': 3}),
        bazar: [const BazarLine(buyerUid: 'sifat', amountPaisa: 184400)],
      );
      expect(r.transfers.length, 3);
      expect(r.transfers.every((t) => t.toUid == 'sifat'), isTrue);
      final total = r.transfers.fold<int>(0, (s, t) => s + t.amountPaisa);
      expect(total, 120814);
      // সবচেয়ে বড় দেনাদার আগে
      expect(r.transfers.first.fromUid, 'shakil');
    });

    test('একাধিক পাওনাদার: লেনদেনের সংখ্যা সর্বোচ্চ (সদস্য - 1)', () {
      final members = [
        const MemberResult(uid: 'a', meals: 0, costPaisa: 0, spentPaisa: 7000),
        const MemberResult(uid: 'b', meals: 0, costPaisa: 0, spentPaisa: 3000),
        const MemberResult(uid: 'c', meals: 0, costPaisa: 6000, spentPaisa: 0),
        const MemberResult(uid: 'd', meals: 0, costPaisa: 4000, spentPaisa: 0),
      ];
      final t = calc.settle(members);
      expect(t.length <= 3, isTrue);
      expect(t.fold<int>(0, (s, x) => s + x.amountPaisa), 10000);
    });
  });
}
