import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mealmanagement/core/dates/app_dates.dart';
import 'package:mealmanagement/data/memory/demo_seed.dart';
import 'package:mealmanagement/data/models/meal_day.dart';

import '../helpers/pump_app.dart';

Future<Map<String, MealEntry>> todayMeals(DemoSession s) async {
  final now = DateTime.now();
  final days = await s.repos.meal
      .watchMonthMeals(s.messId, AppDates.monthId(now))
      .first;
  for (final d in days) {
    if (d.date == AppDates.dayId(now)) return d.entries;
  }
  return const {};
}

void main() {
  setUpAll(() async => initializeDateFormatting());

  testWidgets('Meal entry screen: title, day strip and member rows', (tester) async {
    await pumpApp(tester);
    await tapTab(tester, 'মিল');
    expect(find.text('মিল এন্ট্রি'), findsWidgets);
    expect(find.text('দুপুর'), findsWidgets);
    expect(find.text('রাত'), findsWidgets);
    expect(find.text('Sifat'), findsWidgets);
    expect(find.text('Ariful'), findsWidgets);
    expect(find.text('সবাই উপস্থিত'), findsOneWidget);
    expect(find.text('এই দিনের মোট মিল'), findsOneWidget);
  });

  testWidgets('Save is disabled until something changes', (tester) async {
    await pumpApp(tester);
    await tapTab(tester, 'মিল');
    expect(buttonEnabled(tester, 'সংরক্ষণ করুন'), isFalse);
    await tester.tap(find.text('সবাই উপস্থিত'));
    await tester.pumpAndSettle();
    expect(buttonEnabled(tester, 'সংরক্ষণ করুন'), isTrue);
  });

  testWidgets('"Everyone present" is only a draft until Save', (tester) async {
    final s = await pumpApp(tester);
    await tapTab(tester, 'মিল');
    await tester.tap(find.text('সবাই উপস্থিত'));
    await tester.pumpAndSettle();
    expect((await todayMeals(s)).length, lessThan(5),
        reason: 'nothing is written before Save');

    await tester.tap(find.text('সংরক্ষণ করুন'));
    await tester.pumpAndSettle();
    final saved = await todayMeals(s);
    expect(saved.length, 5);
    expect(saved.values.every((e) => e.l == 1 && e.d == 1), isTrue);
    expect(find.text('মিল সংরক্ষণ হয়েছে'), findsOneWidget);
    expect(buttonEnabled(tester, 'সংরক্ষণ করুন'), isFalse);
  });

  testWidgets('one Save = one history entry per changed member', (tester) async {
    final s = await pumpApp(tester);
    final before = (await s.repos.history.watchHistory(s.messId).first).length;
    await tapTab(tester, 'মিল');
    await tester.tap(find.text('সবাই উপস্থিত'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('সংরক্ষণ করুন'));
    await tester.pumpAndSettle();
    final after = (await s.repos.history.watchHistory(s.messId).first).length;
    expect(after - before, 5);
  });

  testWidgets('guest sheet: add a lunch guest for the first member', (tester) async {
    final s = await pumpApp(tester);
    await tapTab(tester, 'মিল');
    await tester.tap(find.text('+ অতিথি').first);
    await tester.pumpAndSettle();
    expect(find.text('গেস্ট মিল'), findsWidgets);

    await tester.tap(find.byTooltip('বাড়ান').first); // lunch guests +1
    await tester.pumpAndSettle();
    await tester.tap(find.text('সেভ'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('সংরক্ষণ করুন'));
    await tester.pumpAndSettle();
    final sifat = (await todayMeals(s))['u_sifat']!;
    expect(sifat.lg, 1);
    expect(sifat.dg, 0);
  });

  testWidgets('guest sheet: guests cannot go below zero', (tester) async {
    await pumpApp(tester);
    await tapTab(tester, 'মিল');
    await tester.tap(find.text('+ অতিথি').first);
    await tester.pumpAndSettle();
    // both "decrease" buttons start disabled at 0
    final minus = tester.widgetList<IconButton>(find.widgetWithIcon(IconButton, Icons.remove_circle_outline));
    expect(minus.every((b) => b.onPressed == null), isTrue);
  });

  testWidgets('guest sheet: Cancel changes nothing', (tester) async {
    final s = await pumpApp(tester);
    await tapTab(tester, 'মিল');
    await tester.tap(find.text('+ অতিথি').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('বাড়ান').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('বাতিল'));
    await tester.pumpAndSettle();
    expect(buttonEnabled(tester, 'সংরক্ষণ করুন'), isFalse);
    expect((await todayMeals(s))['u_sifat']?.lg ?? 0, 0);
  });

  testWidgets('sheet view and back to day view', (tester) async {
    await pumpApp(tester);
    await tapTab(tester, 'মিল');
    await tapTooltip(tester, 'শিট');
    expect(find.text('তারিখ'), findsWidgets);
    expect(find.text('সবাই উপস্থিত'), findsNothing);
    expect(find.text('মোট মিল'), findsWidgets);

    await tapTooltip(tester, 'দিন');
    expect(find.text('সবাই উপস্থিত'), findsOneWidget);
  });

  testWidgets('a settled month cannot be edited', (tester) async {
    final s = await pumpApp(tester);
    await s.repos.month.settle(
        s.messId, AppDates.monthId(DateTime.now()), s.actor);
    await tester.pumpAndSettle();
    await tapTab(tester, 'মিল');
    expect(find.text('এই মাস সেটল করা হয়েছে, তাই পরিবর্তন করা যাবে না'),
        findsOneWidget);
    expect(buttonEnabled(tester, 'সবাই উপস্থিত'), isFalse);
  });

  testWidgets('English mode shows English labels', (tester) async {
    await pumpApp(tester);
    await openSettings(tester);
    await tapText(tester, 'EN');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tapTab(tester, 'Meals');
    expect(find.text('Meal entry'), findsWidgets);
    expect(find.text('Everyone present'), findsOneWidget);
    expect(find.text('Lunch'), findsWidgets);
    expect(find.text('Dinner'), findsWidgets);
  });
}
