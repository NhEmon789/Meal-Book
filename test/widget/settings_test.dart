import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mealmanagement/core/dates/app_dates.dart';
import 'package:mealmanagement/core/providers/app_providers.dart';
import 'package:mealmanagement/core/settings/settings_provider.dart';

import '../helpers/pump_app.dart';

void main() {
  setUpAll(() async => initializeDateFormatting());

  testWidgets('avatar on Home opens Settings with the profile', (tester) async {
    await pumpApp(tester);
    await openSettings(tester);
    expect(find.text('সেটিংস'), findsWidgets);
    expect(find.text('Sifat'), findsWidgets);
    expect(find.text('ব্যক্তিগত পছন্দ'), findsOneWidget);
    expect(find.text('মেস ব্যবস্থাপনা'), findsOneWidget);
    expect(find.text('সদস্য ও আমন্ত্রণ'), findsOneWidget);
    expect(find.text('বাজারের দায়িত্ব'), findsOneWidget);
    expect(find.text('মাসের হিসাব'), findsOneWidget);
  });

  testWidgets('switching to English updates the whole app at once', (tester) async {
    await pumpApp(tester);
    await openSettings(tester);
    await tapText(tester, 'EN');
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Personal preferences'), findsOneWidget);
    expect(containerOf(tester).read(settingsProvider).locale.languageCode, 'en');

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Who gets how much'), findsOneWidget);
  });

  testWidgets('dark theme switch', (tester) async {
    await pumpApp(tester);
    await openSettings(tester);
    expect(containerOf(tester).read(settingsProvider).themeMode, ThemeMode.system);
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(containerOf(tester).read(settingsProvider).themeMode, ThemeMode.dark);
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(containerOf(tester).read(settingsProvider).themeMode, ThemeMode.light);
  });

  testWidgets('Bangla digits switch changes numbers on Home', (tester) async {
    await pumpApp(tester);
    expect(find.text('৳১,৮৪৪.০০'), findsWidgets);
    await openSettings(tester);
    await tester.tap(find.byType(Switch).at(1));
    await tester.pumpAndSettle();
    expect(containerOf(tester).read(settingsProvider).banglaDigits, isFalse);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('৳1,844.00'), findsWidgets);
    expect(find.text('৳১,৮৪৪.০০'), findsNothing);
  });

  testWidgets('"Start next month" creates the next month once, then locks', (tester) async {
    final s = await pumpApp(tester);
    final now = DateTime.now();
    final next = DateTime(now.year, now.month + 1, 1);

    await openSettings(tester);
    await tapText(tester, 'পরের মাস শুরু করুন');

    final months = await s.repos.month.watchMonths(s.messId).first;
    expect(months.map((m) => m.id), [AppDates.monthId(next), AppDates.monthId(now)]);
    expect(months.first.participantUids.length, 5);
    expect(months.first.dutyBlocks, isNotEmpty);

    expect(find.text('পরের মাস আগেই শুরু করা আছে'), findsOneWidget);
    // tapping again must not create a third month
    await tapText(tester, 'পরের মাস শুরু করুন');
    expect((await s.repos.month.watchMonths(s.messId).first).length, 2);
  });

  testWidgets('settle / reopen from Settings', (tester) async {
    final s = await pumpApp(tester);
    final id = AppDates.monthId(DateTime.now());
    await openSettings(tester);

    await tapText(tester, 'মাস সেটল করুন');
    await tapText(tester, 'নিশ্চিত করুন');
    expect((await s.repos.month.watchMonth(s.messId, id).first)!.isOpen, isFalse);
    expect(find.text('মাস আবার খুলুন'), findsOneWidget);

    await tapText(tester, 'মাস আবার খুলুন');
    await tapText(tester, 'নিশ্চিত করুন');
    expect((await s.repos.month.watchMonth(s.messId, id).first)!.isOpen, isTrue);
  });

  testWidgets('cancelling the confirm dialog changes nothing', (tester) async {
    final s = await pumpApp(tester);
    final id = AppDates.monthId(DateTime.now());
    await openSettings(tester);
    await tapText(tester, 'মাস সেটল করুন');
    await tapText(tester, 'বাতিল');
    expect((await s.repos.month.watchMonth(s.messId, id).first)!.isOpen, isTrue);
  });

  testWidgets('a non-admin cannot settle', (tester) async {
    final s = await pumpApp(tester);
    await s.repos.mess.transferAdmin(s.messId, 'u_emon', s.actor);
    await tester.pumpAndSettle();
    final id = AppDates.monthId(DateTime.now());

    await openSettings(tester);
    expect(find.text('পরের মাস শুরু করুন'), findsNothing);
    await tapText(tester, 'মাস সেটল করুন');
    expect(find.text('এই কাজের অনুমতি নেই'), findsOneWidget);
    expect((await s.repos.month.watchMonth(s.messId, id).first)!.isOpen, isTrue);
  });

  testWidgets('copy button on the members screen shows a confirmation', (tester) async {
    tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async => null);
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null));

    final s = await pumpApp(tester);
    await openSettings(tester);
    await tapText(tester, 'সদস্য ও আমন্ত্রণ');
    final code = (await s.repos.mess.watchMess(s.messId).first)!.inviteCode;
    expect(find.text(code), findsOneWidget);
    await tapText(tester, 'কপি');
    expect(find.text('কোড কপি হয়েছে'), findsOneWidget);
    expect(find.text(code), findsOneWidget, reason: 'code unchanged');
    expect(containerOf(tester).read(actorProvider).name, 'Sifat');
  });
}
