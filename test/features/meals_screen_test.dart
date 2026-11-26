import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mealmanagement/app.dart';
import 'package:mealmanagement/core/dates/app_dates.dart';
import 'package:mealmanagement/core/providers/app_providers.dart';
import 'package:mealmanagement/data/memory/demo_seed.dart';

void main() {
  setUpAll(() async => initializeDateFormatting());

  testWidgets('"সবাই উপস্থিত" writes lunch+dinner for everyone', (
    tester,
  ) async {
    final session = await createDemoSession();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [demoSessionProvider.overrideWithValue(session)],
        child: const MealManagerApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('মিল').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('সবাই উপস্থিত'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('সংরক্ষণ করুন'));
    await tester.pumpAndSettle();

    final now = DateTime.now();
    final days = await session.repos.meal
        .watchMonthMeals(session.messId, AppDates.monthId(now))
        .first;
    final today = days.firstWhere((d) => d.date == AppDates.dayId(now));
    expect(today.entries.length, 5);
    expect(today.entries.values.every((e) => e.l == 1 && e.d == 1), isTrue);
  });
}
