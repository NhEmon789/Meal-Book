import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mealmanagement/app.dart';
import 'package:mealmanagement/core/providers/app_providers.dart';
import 'package:mealmanagement/core/widgets/profile_button.dart';
import 'package:mealmanagement/data/memory/demo_seed.dart';
import 'package:mealmanagement/data/models/bazar_entry.dart';
import 'package:mealmanagement/data/models/history_entry.dart';
import 'package:mealmanagement/data/models/meal_day.dart';
import 'package:mealmanagement/data/models/mess.dart';
import 'package:mealmanagement/data/models/month_doc.dart';

/// Phone-sized (600 x 1300 logical px). The test font is wider than the real
/// font, so the screen is a bit bigger than a real phone to avoid false overflows.
Future<DemoSession> pumpApp(WidgetTester tester, {DemoSession? session}) async {
  tester.view.physicalSize = const Size(1200, 2600);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
  final s = session ?? await createDemoSession();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [demoSessionProvider.overrideWithValue(s)],
      child: const MealManagerApp(),
    ),
  );
  await tester.settle();
  return s;
}

ProviderContainer containerOf(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(MealManagerApp)));

/// Taps a bottom navigation tab by its label.
Future<void> tapTab(WidgetTester tester, String label) async {
  await tester.tap(find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  ));
  await tester.settle();
}

/// Scrolls the text into view (a ListView only builds what is on screen) and taps it.
Future<void> tapText(WidgetTester tester, String text) async {
  final f = find.text(text);
  if (f.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      f,
      300,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(f.first);
  await tester.settle();
  await tester.tap(f.first);
  await tester.settle();
}

Future<void> tapTooltip(WidgetTester tester, String tip) async {
  await tester.tap(find.byTooltip(tip).first);
  await tester.settle();
}

/// Home -> profile avatar -> Settings.
Future<void> openSettings(WidgetTester tester) async {
  await tester.tap(find.byType(ProfileButton));
  await tester.settle();
}

bool buttonEnabled(WidgetTester tester, String label) {
  final b = find.ancestor(
    of: find.text(label),
    matching: find.bySubtype<ButtonStyleButton>(),
  );
  return tester.widget<ButtonStyleButton>(b.first).enabled;
}

/// pumpAndSettle that gives up after 3 seconds of fake time. A screen that
/// animates forever then fails fast with "pumpAndSettle timed out" instead of
/// hanging for 30 s and breaking the next test.
extension SettleX on WidgetTester {
  Future<int> settle() => pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 3),
      );
}

/// App-bar back button. tester.pageBack() looks for the English "Back"
/// tooltip, which does not exist in the Bangla app.
Future<void> goBack(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton).first);
  await tester.settle();
}

/// Reads the in-memory data directly (no streams), so tests never wait on
/// an async stream inside the fake-async test zone.
extension DemoRead on DemoSession {
  Mess get mess => repos.store.messes[messId]!;

  MonthDoc? monthDoc(String id) => repos.store.months[messId]?[id];

  List<MonthDoc> monthsList() => (repos.store.months[messId]?.values.toList() ?? <MonthDoc>[])
    ..sort((a, b) => b.id.compareTo(a.id));

  List<BazarEntry> bazarList(String monthId) =>
      (repos.store.bazar[repos.store.key(messId, monthId)]?.values.toList() ?? <BazarEntry>[])
        ..sort((a, b) {
          final c = b.date.compareTo(a.date);
          return c != 0 ? c : b.id.compareTo(a.id);
        });

  List<MealDay> mealDays(String monthId) =>
      (repos.store.meals[repos.store.key(messId, monthId)]?.values.toList() ?? <MealDay>[])
        ..sort((a, b) => a.date.compareTo(b.date));

  /// newest first
  List<HistoryEntry> historyList() =>
      (repos.store.history[messId] ?? <HistoryEntry>[]).reversed.toList();
}
