import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mealmanagement/app.dart';
import 'package:mealmanagement/core/providers/app_providers.dart';
import 'package:mealmanagement/core/widgets/profile_button.dart';
import 'package:mealmanagement/data/memory/demo_seed.dart';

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
  await tester.pumpAndSettle();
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
  await tester.pumpAndSettle();
}

/// Scrolls the text into view (if it is in a list) and taps it.
Future<void> tapText(WidgetTester tester, String text) async {
  final f = find.text(text).first;
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> tapTooltip(WidgetTester tester, String tip) async {
  await tester.tap(find.byTooltip(tip).first);
  await tester.pumpAndSettle();
}

/// Home -> profile avatar -> Settings.
Future<void> openSettings(WidgetTester tester) async {
  await tester.tap(find.byType(ProfileButton));
  await tester.pumpAndSettle();
}

bool buttonEnabled(WidgetTester tester, String label) {
  final b = find.ancestor(
    of: find.text(label),
    matching: find.bySubtype<ButtonStyleButton>(),
  );
  return tester.widget<ButtonStyleButton>(b.first).enabled;
}
/// App-bar back button. tester.pageBack() looks for the English "Back"
/// tooltip, which does not exist in the Bangla app.
Future<void> goBack(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton).first);
  await tester.pumpAndSettle();
}
