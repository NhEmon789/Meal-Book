import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mealmanagement/core/widgets/profile_button.dart';
import 'package:mealmanagement/features/history/history_screen.dart';

import '../helpers/pump_app.dart';

void main() {
  setUpAll(() async => initializeDateFormatting());

  testWidgets('starts on Home with exactly four tabs', (tester) async {
    await pumpApp(tester);
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byType(NavigationDestination),
      ),
      findsNWidgets(4),
    );
    for (final label in ['হোম', 'মিল', 'বাজার', 'হিস্ট্রি']) {
      expect(
        find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
        findsOneWidget,
        reason: label,
      );
    }
    // "Hisab" is no longer a tab
    expect(find.descendant(of: find.byType(NavigationBar), matching: find.text('হিসাব')),
        findsNothing);
  });

  testWidgets('every tab opens its screen', (tester) async {
    await pumpApp(tester);

    await tapTab(tester, 'মিল');
    expect(find.text('মিল এন্ট্রি'), findsWidgets);

    await tapTab(tester, 'বাজার');
    expect(find.text('বাজার খরচ'), findsWidgets);

    await tapTab(tester, 'হিস্ট্রি');
    expect(find.byType(HistoryScreen), findsOneWidget);

    await tapTab(tester, 'হোম');
    expect(find.byType(ProfileButton), findsOneWidget);
  });

  testWidgets('Home shows the month summary, duty and balances', (tester) async {
    await pumpApp(tester);
    expect(find.text('মাস চলছে'), findsOneWidget);
    expect(find.text('৳১,৮৪৪.০০'), findsWidgets); // demo bazar total
    expect(find.text('আজকের বাজারের দায়িত্ব'), findsOneWidget);
    expect(find.text('কার কত পাওনা'), findsOneWidget);
    expect(find.text('বিস্তারিত'), findsOneWidget);
    expect(find.text('Sifat'), findsWidgets);
  });

  testWidgets('Home hero card has no three-dot menu any more', (tester) async {
    await pumpApp(tester);
    expect(find.byIcon(Icons.more_horiz), findsNothing);
  });

  testWidgets('"Details" opens the month summary screen', (tester) async {
    await pumpApp(tester);
    await tapText(tester, 'বিস্তারিত');
    expect(find.text('মাসের হিসাব'), findsOneWidget);
    expect(find.text('প্রতি মিলের খরচ'), findsOneWidget);
    expect(find.text('এইভাবেই হিসাব সমান'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('কার কত পাওনা'), findsOneWidget);
  });

  testWidgets('tab state survives switching tabs', (tester) async {
    await pumpApp(tester);
    await tapTab(tester, 'বাজার');
    await tapTooltip(tester, 'শিট'); // switch the bazar tab to sheet view
    expect(find.text('তারিখ'), findsWidgets);
    await tapTab(tester, 'হোম');
    await tapTab(tester, 'বাজার');
    expect(find.text('তারিখ'), findsWidgets, reason: 'sheet view is kept');
  });
}
