import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mealmanagement/core/dates/app_dates.dart';
import 'package:mealmanagement/core/l10n/gen/app_localizations_bn.dart';
import 'package:mealmanagement/core/utils/duty_utils.dart';
import 'package:mealmanagement/data/memory/demo_seed.dart';
import 'package:mealmanagement/data/models/month_doc.dart';

import '../helpers/pump_app.dart';

String get thisMonth => AppDates.monthId(DateTime.now());

Future<MonthDoc> currentMonth(DemoSession s) async => s.monthDoc(thisMonth)!;

Future<void> openMembers(WidgetTester tester) async {
  await openSettings(tester);
  await tapText(tester, 'সদস্য ও আমন্ত্রণ');
}

Future<void> openDuty(WidgetTester tester) async {
  await openSettings(tester);
  await tapText(tester, 'বাজারের দায়িত্ব');
}

void main() {
  setUpAll(() async => initializeDateFormatting());
  // texts come from the same ARB the app uses, so renaming a label never breaks a test
  final t = AppL10nBn();

  // ------------------------------------------------------------ members
  group('members screen', () {
    testWidgets('banner, list, count and invite code', (tester) async {
      final s = await pumpApp(tester);
      await openMembers(tester);
      expect(find.text('আমাদের সদস্য'), findsOneWidget);
      expect(find.text('৫ জন'), findsOneWidget);
      expect(find.text('এক মেস, এক পরিবার।'), findsOneWidget);
      for (final n in ['Ariful', 'Bayezid', 'Emon', 'Shakil', 'Sifat']) {
        expect(find.text(n), findsWidgets, reason: n);
      }
      expect(find.text('আপনি · সেটআপ অ্যাডমিন'), findsOneWidget);
      final code = s.mess.inviteCode;
      expect(find.text(code), findsOneWidget);
    });

    testWidgets('admin sees a menu on every member except themself', (tester) async {
      await pumpApp(tester);
      await openMembers(tester);
      expect(find.byType(PopupMenuButton<String>), findsNWidgets(4));
    });

    testWidgets('new invite code replaces the old one', (tester) async {
      final s = await pumpApp(tester);
      final old = s.mess.inviteCode;
      await openMembers(tester);
      await tapTooltip(tester, 'নতুন কোড');
      final now = s.mess.inviteCode;
      expect(now, isNot(old));
      expect(find.text(now), findsOneWidget);
    });

    testWidgets('remove a member (with confirmation)', (tester) async {
      final s = await pumpApp(tester);
      await openMembers(tester);
      await tester.tap(find.byType(PopupMenuButton<String>).first); // Ariful
      await tester.settle();
      await tester.tap(find.text('সদস্য সরান'));
      await tester.settle();
      await tester.tap(find.text('নিশ্চিত করুন'));
      await tester.settle();

      final mess = s.mess;
      expect(mess.memberUids, isNot(contains('u_ariful')));
      expect(find.text('৪ জন'), findsOneWidget);
    });

    testWidgets('cancelling the removal keeps everyone', (tester) async {
      final s = await pumpApp(tester);
      await openMembers(tester);
      await tester.tap(find.byType(PopupMenuButton<String>).first);
      await tester.settle();
      await tester.tap(find.text('সদস্য সরান'));
      await tester.settle();
      await tester.tap(find.text('বাতিল'));
      await tester.settle();
      final mess = s.mess;
      expect(mess.memberUids.length, 5);
    });

    testWidgets('hand over the admin role: menus disappear', (tester) async {
      final s = await pumpApp(tester);
      await openMembers(tester);
      await tester.tap(find.byType(PopupMenuButton<String>).first);
      await tester.settle();
      await tester.tap(find.text('অ্যাডমিন করুন'));
      await tester.settle();
      await tester.tap(find.text('নিশ্চিত করুন'));
      await tester.settle();

      final mess = s.mess;
      expect(mess.adminUid, 'u_ariful');
      expect(find.byType(PopupMenuButton<String>), findsNothing);
    });

    testWidgets('month participants: untick one member', (tester) async {
      final s = await pumpApp(tester);
      await openMembers(tester);
      expect(find.text('এই মাসের সদস্য'), findsOneWidget);
      final box = find.byType(CheckboxListTile).first; // Ariful
      await tester.ensureVisible(box);
      await tester.settle();
      await tester.tap(box);
      await tester.settle();
      final m = await currentMonth(s);
      expect(m.participantUids.length, 4);
      expect(m.participantUids, isNot(contains('u_ariful')));
    });

    testWidgets('participants are locked once the month is settled', (tester) async {
      final s = await pumpApp(tester);
      await s.repos.month.settle(s.messId, thisMonth, s.actor);
      await tester.settle();
      await openMembers(tester);
      final box = find.byType(CheckboxListTile).first;
      await tester.ensureVisible(box);
      await tester.settle();
      expect(tester.widget<CheckboxListTile>(box).onChanged, isNull);
    });
  });

  // --------------------------------------------------------------- duty
  group('duty screen', () {
    testWidgets('hero, calendar and duty list', (tester) async {
      await pumpApp(tester);
      await openDuty(tester);
      expect(find.text('আজকের দায়িত্ব'), findsOneWidget);
      expect(find.text('দায়িত্বের তালিকা'), findsOneWidget);
      expect(find.byTooltip('দায়িত্ব বদলান'), findsNWidgets(5));
      expect(find.text('দায়িত্ব মানে জমা নয় — বাজারের খরচই আপনার অবদান।'),
          findsOneWidget);
    });

    testWidgets('edit sheet opens; Cancel leaves the duty unchanged', (tester) async {
      final s = await pumpApp(tester);
      final before = dutyRanges(await currentMonth(s)).map((r) => '${r.uid}${r.from}${r.to}').toList();
      await openDuty(tester);
      await tapTooltip(tester, 'দায়িত্ব বদলান');
      expect(find.text('কে বাজার করবেন'), findsOneWidget);
      expect(find.text('পাশের ব্লকের তারিখ নিজে ঠিক হয়ে যাবে, তাই ফাঁক বা ওভারল্যাপ হবে না।'),
          findsOneWidget);
      await tester.tap(find.text('বাতিল'));
      await tester.settle();
      final after = dutyRanges(await currentMonth(s)).map((r) => '${r.uid}${r.from}${r.to}').toList();
      expect(after, before);
    });

    testWidgets('saving an edit without changes keeps full coverage', (tester) async {
      final s = await pumpApp(tester);
      await openDuty(tester);
      await tapTooltip(tester, 'দায়িত্ব বদলান');
      await tester.tap(find.text('সেভ'));
      await tester.settle();
      final ranges = dutyRanges(await currentMonth(s));
      expect(ranges.fold<int>(0, (a, r) => a + r.days),
          AppDates.daysOfMonth(thisMonth).length);
    });

    testWidgets('"Add duty" gives today to the chosen member (Sifat)', (tester) async {
      final s = await pumpApp(tester);
      await openDuty(tester);
      await tapText(tester, 'দায়িত্ব যোগ করুন');
      await tester.tap(find.text('সেভ'));
      await tester.settle();
      final m = await currentMonth(s);
      expect(dutyUidFor(m, AppDates.dayId(DateTime.now())), 'u_sifat');
      // still no gaps and no overlaps
      expect(dutyRanges(m).fold<int>(0, (a, r) => a + r.days),
          AppDates.daysOfMonth(thisMonth).length);
    });

    testWidgets('"Re-split" opens the date picker', (tester) async {
      await pumpApp(tester);
      await openDuty(tester);
      await tapText(tester, 'ডিউটি আবার ভাগ করুন');
      expect(find.byType(DatePickerDialog), findsOneWidget);
      await tester.tapAt(const Offset(5, 5)); // tap the barrier to dismiss
      await tester.settle();
      expect(find.byType(DatePickerDialog), findsNothing);
    });

    testWidgets('a settled month cannot be edited', (tester) async {
      final s = await pumpApp(tester);
      await s.repos.month.settle(s.messId, thisMonth, s.actor);
      await tester.settle();
      await openDuty(tester);
      expect(find.byTooltip('দায়িত্ব বদলান'), findsNothing);
      expect(find.text('দায়িত্ব যোগ করুন'), findsNothing);
    });

    testWidgets('a non-admin only sees the duty', (tester) async {
      final s = await pumpApp(tester);
      await s.repos.mess.transferAdmin(s.messId, 'u_emon', s.actor);
      await tester.settle();
      await openDuty(tester);
      expect(find.text('দায়িত্বের তালিকা'), findsOneWidget);
      expect(find.byTooltip('দায়িত্ব বদলান'), findsNothing);
      expect(find.text('দায়িত্ব যোগ করুন'), findsNothing);
    });
  });

  // ------------------------------------------------------------ summary
  group('summary screen', () {
    Future<void> openSummary(WidgetTester tester) async {
      await tapText(tester, 'বিস্তারিত');
    }

    testWidgets('rate card, table headers, transfers and note', (tester) async {
      await pumpApp(tester);
      await openSummary(tester);
      expect(find.text('মাসের হিসাব'), findsOneWidget);
      expect(find.text('চলমান (provisional)'), findsOneWidget);
      expect(find.text('প্রতি মিলের খরচ'), findsOneWidget);
      for (final h in ['সদস্য', 'মিল', 'বাজার', 'মিল খরচ', 'হিসাব']) {
        expect(find.text(h), findsWidgets, reason: h);
      }
      expect(find.text('এইভাবেই হিসাব সমান'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text(t.paymentNote),
        300,
        scrollable: find.byType(Scrollable).first,
      );
    });

    testWidgets('never shows the word "Due"', (tester) async {
      await pumpApp(tester);
      await openSummary(tester);
      expect(find.textContaining('Due'), findsNothing);
      expect(find.textContaining('due'), findsNothing);
    });

    testWidgets('admin can settle from the summary', (tester) async {
      final s = await pumpApp(tester);
      await openSummary(tester);
      await tester.scrollUntilVisible(
        find.text(t.settleMonth),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text(t.settleMonth));
      await tester.settle();
      await tester.tap(find.text('নিশ্চিত করুন'));
      await tester.settle();
      expect((await currentMonth(s)).isOpen, isFalse);
      expect(find.text(t.reopenMonth), findsOneWidget);
      expect(find.text('চূড়ান্ত'), findsWidgets, reason: 'rate becomes final');
    });

    testWidgets('a non-admin has no settle button', (tester) async {
      final s = await pumpApp(tester);
      await s.repos.mess.transferAdmin(s.messId, 'u_emon', s.actor);
      await tester.settle();
      await openSummary(tester);
      await tester.scrollUntilVisible(
        find.text(t.paymentNote),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(t.settleMonth), findsNothing);
    });
  });
}
