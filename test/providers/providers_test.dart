import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mealmanagement/core/dates/app_dates.dart';
import 'package:mealmanagement/core/providers/app_providers.dart';
import 'package:mealmanagement/core/settings/settings_provider.dart';
import 'package:mealmanagement/core/utils/duty_utils.dart';
import 'package:mealmanagement/data/memory/demo_seed.dart';
import 'package:mealmanagement/data/models/meal_day.dart';
import 'package:mealmanagement/features/summary/summary_providers.dart';

Future<ProviderContainer> demoContainer() async {
  final session = await createDemoSession();
  final c = ProviderContainer(
    overrides: [demoSessionProvider.overrideWithValue(session)],
  );
  addTearDown(c.dispose);
  // A StreamProvider that is only read (nobody listens) can stay paused and
  // never emit, so `await provider.future` would hang. Keep them listened to.
  c.listen(monthsProvider, (_, _) {});
  c.listen(selectedMonthProvider, (_, _) {});
  c.listen(membersProvider, (_, _) {});
  c.listen(monthMealsProvider, (_, _) {});
  c.listen(monthBazarProvider, (_, _) {});
  c.listen(messProvider, (_, _) {});
  c.listen(historyProvider, (_, _) {});
  return c;
}

void main() {
  setUpAll(() async => initializeDateFormatting());

  group('demo seed', () {
    test('one mess, five members, Sifat is admin', () async {
      final s = await createDemoSession();
      final mess = await s.repos.mess.watchMess(s.messId).first;
      final members = await s.repos.mess.watchMembers(s.messId).first;
      expect(mess!.adminUid, s.actor.uid);
      expect(s.actor.name, 'Sifat');
      expect(members.map((m) => m.name),
          ['Ariful', 'Bayezid', 'Emon', 'Shakil', 'Sifat']);
    });

    test('current month is open with 5 participants and bazar 1844 taka', () async {
      final s = await createDemoSession();
      final id = AppDates.monthId(DateTime.now());
      final month = (await s.repos.month.watchMonth(s.messId, id).first)!;
      expect(month.isOpen, isTrue);
      expect(month.participantUids.length, 5);
      final bazar = await s.repos.bazar.watchBazar(s.messId, id).first;
      expect(bazar.fold<int>(0, (a, b) => a + b.amountPaisa), 184400);
    });

    test('duty covers every day of the month exactly once', () async {
      final s = await createDemoSession();
      final id = AppDates.monthId(DateTime.now());
      final month = (await s.repos.month.watchMonth(s.messId, id).first)!;
      final ranges = dutyRanges(month);
      final total = ranges.fold<int>(0, (a, r) => a + r.days);
      expect(total, AppDates.daysOfMonth(id).length);
      for (final d in AppDates.daysOfMonth(id)) {
        expect(dutyUidFor(month, AppDates.dayId(d)), isNotNull,
            reason: AppDates.dayId(d));
      }
    });
  });

  group('app providers', () {
    test('selected month starts at the current month and can change', () async {
      final c = await demoContainer();
      expect(c.read(selectedMonthIdProvider), AppDates.monthId(DateTime.now()));
      expect((await c.read(selectedMonthProvider.future))!.isOpen, isTrue);

      c.read(selectedMonthIdProvider.notifier).select('2030-01');
      expect(c.read(selectedMonthIdProvider), '2030-01');
      expect(await c.read(selectedMonthProvider.future), isNull);
    });

    test('admin flag follows the current actor', () async {
      final c = await demoContainer();
      await c.read(messProvider.future);
      expect(c.read(isAdminProvider), isTrue);

      final s = c.read(demoSessionProvider);
      await s.repos.mess.transferAdmin(s.messId, 'u_emon', s.actor);
      await c.read(messProvider.future);
      await Future<void>.delayed(Duration.zero);
      expect(c.read(isAdminProvider), isFalse);
    });

    test('summaryProvider matches the stored meals and bazar', () async {
      final c = await demoContainer();
      await c.read(selectedMonthProvider.future);
      await c.read(monthMealsProvider.future);
      await c.read(monthBazarProvider.future);
      final summary = c.read(summaryProvider)!;
      expect(summary.totalBazarPaisa, 184400);
      expect(summary.members.length, 5);
      expect(summary.members.fold<int>(0, (a, m) => a + m.costPaisa), 184400);
      expect(summary.members.fold<int>(0, (a, m) => a + m.net), 0);
    });

    test('summary reacts to a new meal', () async {
      final c = await demoContainer();
      await c.read(selectedMonthProvider.future);
      await c.read(monthMealsProvider.future);
      await c.read(monthBazarProvider.future);
      final before = c.read(summaryProvider)!.totalMeals;

      final s = c.read(demoSessionProvider);
      final now = DateTime.now();
      await s.repos.meal.setMeal(
        messId: s.messId,
        monthId: AppDates.monthId(now),
        date: AppDates.dayId(now),
        memberUid: 'u_ariful',
        entry: const MealEntry(l: 1, lg: 2),
        actor: s.actor,
      );
      await c.read(monthMealsProvider.future);
      await Future<void>.delayed(Duration.zero);
      final after = c.read(summaryProvider)!;
      expect(after.totalMeals, before + 3);
      expect(after.of('u_ariful')!.meals, 3);
    });
  });

  group('settings', () {
    test('defaults', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final s = c.read(settingsProvider);
      expect(s.locale, const Locale('bn'));
      expect(s.banglaDigits, isTrue);
      expect(s.themeMode, ThemeMode.system);
    });

    test('setters and the derived format', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final n = c.read(settingsProvider.notifier);

      expect(c.read(formatProvider).money(184400), '৳১,৮৪৪.০০');
      n.setBanglaDigits(false);
      expect(c.read(formatProvider).money(184400), '৳1,844.00');
      n.setLocale(const Locale('en'));
      expect(c.read(formatProvider).languageCode, 'en');
      n.setThemeMode(ThemeMode.dark);
      expect(c.read(settingsProvider).themeMode, ThemeMode.dark);
      // the other settings are untouched
      expect(c.read(settingsProvider).locale, const Locale('en'));
      expect(c.read(settingsProvider).banglaDigits, isFalse);
    });
  });
}
