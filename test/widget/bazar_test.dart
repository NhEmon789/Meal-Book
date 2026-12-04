import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mealmanagement/core/dates/app_dates.dart';
import 'package:mealmanagement/data/memory/demo_seed.dart';
import 'package:mealmanagement/data/models/bazar_entry.dart';

import '../helpers/pump_app.dart';

Future<List<BazarEntry>> bazarOf(DemoSession s) async =>
    s.bazarList(AppDates.monthId(DateTime.now()));

void main() {
  setUpAll(() async => initializeDateFormatting());

  testWidgets('list shows the summary, the entries and the add button', (tester) async {
    await pumpApp(tester);
    await tapTab(tester, 'বাজার');
    expect(find.text('বাজার খরচ'), findsWidgets);
    expect(find.text('মোট বাজার'), findsWidgets);
    expect(find.text('২টি এন্ট্রি'), findsOneWidget);
    expect(find.text('চাল, ডাল, তেল'), findsOneWidget);
    expect(find.text('মাছ, সবজি'), findsOneWidget);
    expect(find.text('বাজার যোগ করুন'), findsOneWidget);
    // per-buyer totals in the summary card: Sifat 1200 / Emon 644
    expect(find.text('৳১,২০০'), findsWidgets);
    expect(find.text('৳৬৪৪'), findsWidgets);
  });

  testWidgets('add an entry', (tester) async {
    final s = await pumpApp(tester);
    await tapTab(tester, 'বাজার');
    await tapText(tester, 'বাজার যোগ করুন');
    await tester.enterText(find.byType(TextField).first, '500');
    await tester.enterText(find.byType(TextField).last, 'ডিম');
    await tester.tap(find.text('সেভ'));
    await tester.settle();

    final all = await bazarOf(s);
    expect(all.length, 3);
    final added = all.firstWhere((e) => e.items == 'ডিম');
    expect(added.amountPaisa, 50000);
    expect(find.text('৩টি এন্ট্রি'), findsOneWidget);
  });

  testWidgets('Bangla digits and commas are accepted as the amount', (tester) async {
    final s = await pumpApp(tester);
    await tapTab(tester, 'বাজার');
    await tapText(tester, 'বাজার যোগ করুন');
    await tester.enterText(find.byType(TextField).first, '১,২৫০.৫০');
    await tester.tap(find.text('সেভ'));
    await tester.settle();
    expect((await bazarOf(s)).any((e) => e.amountPaisa == 125050), isTrue);
  });

  testWidgets('empty or zero amount shows an error and keeps the sheet open', (tester) async {
    final s = await pumpApp(tester);
    await tapTab(tester, 'বাজার');
    await tapText(tester, 'বাজার যোগ করুন');
    await tester.tap(find.text('সেভ'));
    await tester.settle();
    expect(find.text('সঠিক টাকার পরিমাণ লিখুন'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '0');
    await tester.tap(find.text('সেভ'));
    await tester.settle();
    expect(find.text('সঠিক টাকার পরিমাণ লিখুন'), findsOneWidget);
    expect((await bazarOf(s)).length, 2);

    await tester.enterText(find.byType(TextField).first, '10');
    await tester.settle();
    expect(find.text('সঠিক টাকার পরিমাণ লিখুন'), findsNothing,
        reason: 'error clears while typing');
  });

  testWidgets('tap an entry to edit it', (tester) async {
    final s = await pumpApp(tester);
    await tapTab(tester, 'বাজার');
    await tapText(tester, 'মাছ, সবজি');
    expect(find.text('বাজার এডিট'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '700');
    await tester.tap(find.text('সেভ'));
    await tester.settle();
    final e = (await bazarOf(s)).firstWhere((e) => e.items == 'মাছ, সবজি');
    expect(e.amountPaisa, 70000);
  });

  testWidgets('swipe to delete, then Undo', (tester) async {
    final s = await pumpApp(tester);
    await tapTab(tester, 'বাজার');
    await tester.drag(find.text('চাল, ডাল, তেল'), const Offset(-700, 0));
    await tester.settle();

    expect((await bazarOf(s)).where((e) => e.deleted).length, 1);
    expect(find.text('বাজার মুছে ফেলা হয়েছে'), findsOneWidget);
    expect(find.text('চাল, ডাল, তেল'), findsNothing);
    expect(find.text('১টি এন্ট্রি'), findsOneWidget);

    await tester.tap(find.text('আবার ফিরান'));
    await tester.settle();
    expect((await bazarOf(s)).where((e) => e.deleted), isEmpty);
    expect(find.text('চাল, ডাল, তেল'), findsOneWidget);

    // let the snackbar's 4 s timer run out before the test ends
    await tester.pump(const Duration(seconds: 6));
    await tester.settle();
  });

  testWidgets('Trash lists deleted entries and Restore brings them back', (tester) async {
    final s = await pumpApp(tester);
    final e = (await bazarOf(s)).first;
    await s.repos.bazar.softDelete(s.messId, AppDates.monthId(DateTime.now()), e.id, s.actor);
    await tester.settle();
    await tapTab(tester, 'বাজার');

    await tapTooltip(tester, 'ট্র্যাশ');
    expect(find.text('ফিরিয়ে আনুন'), findsOneWidget);
    await tester.tap(find.text('ফিরিয়ে আনুন'));
    await tester.settle();
    expect((await bazarOf(s)).where((x) => x.deleted), isEmpty);
    expect(find.text('ট্র্যাশ খালি'), findsOneWidget);
  });

  testWidgets('empty trash message', (tester) async {
    await pumpApp(tester);
    await tapTab(tester, 'বাজার');
    await tapTooltip(tester, 'ট্র্যাশ');
    expect(find.text('ট্র্যাশ খালি'), findsOneWidget);
  });

  testWidgets('sheet view: table, no add button, tap a row to add for that day', (tester) async {
    await pumpApp(tester);
    await tapTab(tester, 'বাজার');
    await tapTooltip(tester, 'শিট');
    expect(find.text('তারিখ'), findsOneWidget);
    expect(find.text('সদস্য'), findsOneWidget);
    expect(find.text('টাকা'), findsOneWidget);
    expect(find.text('বাজার যোগ করুন'), findsNothing);
    expect(find.text('১,২০০'), findsWidgets);

    await tester.tap(find.text('১,২০০').last);
    await tester.settle();
    expect(find.text('বাজার এডিট'), findsNothing);
    expect(find.text('বাজার যোগ করুন'), findsOneWidget, reason: 'add sheet title');
  });

  testWidgets('a settled month hides the add button and blocks swipe', (tester) async {
    final s = await pumpApp(tester);
    await s.repos.month.settle(s.messId, AppDates.monthId(DateTime.now()), s.actor);
    await tester.settle();
    await tapTab(tester, 'বাজার');
    expect(find.text('বাজার যোগ করুন'), findsNothing);

    await tester.drag(find.text('চাল, ডাল, তেল'), const Offset(-700, 0));
    await tester.settle();
    expect((await bazarOf(s)).where((e) => e.deleted), isEmpty);
    expect(find.byType(Dismissible), findsNWidgets(2)); // still there
  });
}
