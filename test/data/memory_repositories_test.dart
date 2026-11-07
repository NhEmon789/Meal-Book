import 'package:flutter_test/flutter_test.dart';
import 'package:mealmanagement/data/memory/memory_repositories.dart';
import 'package:mealmanagement/data/models/history_entry.dart';
import 'package:mealmanagement/data/models/month_doc.dart';
import 'package:mealmanagement/data/repositories/actor.dart';
import 'package:mealmanagement/data/repositories/repo_exception.dart';
import 'package:mealmanagement/features/admin/duty_splitter.dart';
import 'package:mealmanagement/features/summary/month_calculator.dart';

Matcher throwsRepo(RepoErrorCode code) =>
    throwsA(isA<RepoException>().having((e) => e.code, 'code', code));

void main() {
  const sifat = Actor('a', 'Sifat');
  const emon = Actor('b', 'Emon');
  const monthId = '2026-10';

  late MemoryRepositories r;
  late String messId;

  Future<void> setupMessAndMonth() async {
    r = MemoryRepositories();
    final mess = await r.mess.createMess(actor: sifat, name: 'আমাদের মেস');
    messId = mess.id;
    await r.mess.joinWithCode(actor: emon, code: mess.inviteCode.toLowerCase());
    final blocks = const DutySplitter().split(
      uids: ['a', 'b'],
      start: DateTime.utc(2026, 10, 1),
      end: DateTime.utc(2026, 10, 31),
    );
    await r.month.startMonth(
      messId: messId,
      month: MonthDoc(
        id: monthId,
        startDate: DateTime.utc(2026, 10, 1),
        endDate: DateTime.utc(2026, 10, 31),
        participantUids: ['a', 'b'],
        dutyBlocks: blocks,
      ),
      actor: sifat,
    );
  }

  test('মেস তৈরি, কোড দিয়ে জয়েন, ভুল কোড', () async {
    r = MemoryRepositories();
    final mess = await r.mess.createMess(actor: sifat, name: 'টেস্ট');
    expect(mess.adminUid, 'a');
    expect(mess.inviteCode.length, 6);

    final joined = await r.mess.joinWithCode(
      actor: emon,
      code: ' ${mess.inviteCode.toLowerCase()} ',
    );
    expect(joined.memberUids, ['a', 'b']);

    await expectLater(
      r.mess.joinWithCode(actor: emon, code: 'XXXXXX'),
      throwsRepo(RepoErrorCode.invalidCode),
    );

    final members = await r.mess.watchMembers(mess.id).first;
    expect(members.map((m) => m.name).toSet(), {'Sifat', 'Emon'});
  });

  test('শুধু admin মাস শুরু করতে পারে', () async {
    r = MemoryRepositories();
    final mess = await r.mess.createMess(actor: sifat, name: 'টেস্ট');
    await r.mess.joinWithCode(actor: emon, code: mess.inviteCode);
    await expectLater(
      r.month.startMonth(
        messId: mess.id,
        month: MonthDoc(
          id: monthId,
          startDate: DateTime.utc(2026, 10, 1),
          endDate: DateTime.utc(2026, 10, 31),
          participantUids: ['a', 'b'],
        ),
        actor: emon,
      ),
      throwsRepo(RepoErrorCode.notAllowed),
    );
  });

  test('মিল, বাজার ও হিসাব: MonthCalculator-এর সাথে একসাথে', () async {
    await setupMessAndMonth();

    await r.meal.setMeal(
      messId: messId,
      monthId: monthId,
      date: '2026-10-01',
      memberUid: 'a',
      entry: const MealEntry(l: 1, d: 1),
      actor: sifat,
    );
    await r.meal.setMeal(
      messId: messId,
      monthId: monthId,
      date: '2026-10-01',
      memberUid: 'b',
      entry: const MealEntry(l: 1),
      actor: emon,
    );
    await r.meal.setAllPresent(
      messId: messId,
      monthId: monthId,
      date: '2026-10-02',
      uids: ['a', 'b'],
      actor: emon,
    );
    await r.bazar.add(
      messId: messId,
      monthId: monthId,
      date: '2026-10-01',
      buyerUid: 'a',
      amountPaisa: 700000,
      items: 'চাল, ডাল',
      actor: sifat,
    );

    final days = await r.meal.watchMonthMeals(messId, monthId).first;
    final bazar = await r.bazar.watchBazar(messId, monthId).first;
    final result = const MonthCalculator().calculate(
      participantUids: ['a', 'b'],
      days: {for (final d in days) d.date: d.entries},
      bazar: bazar.map((e) => e.toLine()).toList(),
    );

    expect(result.totalMeals, 7); // a=4, b=3
    expect(result.of('a')!.netPaisa, 300000);
    expect(result.of('b')!.netPaisa, -300000);
    expect(result.transfers.single.fromUid, 'b');
  });

  test('সবাই উপস্থিত: গেস্ট অপরিবর্তিত থাকে', () async {
    await setupMessAndMonth();
    await r.meal.setMeal(
      messId: messId,
      monthId: monthId,
      date: '2026-10-03',
      memberUid: 'a',
      entry: const MealEntry(lg: 2),
      actor: sifat,
    );
    await r.meal.setAllPresent(
      messId: messId,
      monthId: monthId,
      date: '2026-10-03',
      uids: ['a', 'b'],
      actor: sifat,
    );
    final days = await r.meal.watchMonthMeals(messId, monthId).first;
    final a = days.single.entries['a']!;
    expect([a.l, a.lg, a.d, a.dg], [1, 2, 1, 0]);
  });

  test('বাজার: soft delete, Trash, restore', () async {
    await setupMessAndMonth();
    final e = await r.bazar.add(
      messId: messId,
      monthId: monthId,
      date: '2026-10-01',
      buyerUid: 'a',
      amountPaisa: 5000,
      items: 'তেল',
      actor: sifat,
    );

    await r.bazar.softDelete(messId, monthId, e.id, emon);
    var list = await r.bazar.watchBazar(messId, monthId).first;
    expect(list.single.deleted, isTrue);
    expect(list.single.updatedBy, 'b');

    await r.bazar.restore(messId, monthId, e.id, sifat);
    list = await r.bazar.watchBazar(messId, monthId).first;
    expect(list.single.deleted, isFalse);

    // সম্পাদনা: যে কোনো সদস্য পারে
    await r.bazar.update(
      messId: messId,
      monthId: monthId,
      entry: list.single.copyWith(amountPaisa: 6000),
      actor: emon,
    );
    list = await r.bazar.watchBazar(messId, monthId).first;
    expect(list.single.amountPaisa, 6000);
    expect(list.single.createdBy, 'a');
  });

  test('history: প্রতিটি পরিবর্তন লেখা হয়, নতুন আগে', () async {
    await setupMessAndMonth();
    final e = await r.bazar.add(
      messId: messId,
      monthId: monthId,
      date: '2026-10-01',
      buyerUid: 'a',
      amountPaisa: 5000,
      items: 'তেল',
      actor: sifat,
    );
    await r.bazar.softDelete(messId, monthId, e.id, emon);

    final h = await r.history.watchHistory(messId).first;
    expect(h.first.action, HistoryAction.delete);
    expect(h.first.entity, HistoryEntity.bazar);
    expect(h.first.actorName, 'Emon');
    expect(h.first.before['deleted'], false);
    expect(h.first.after['deleted'], true);
    expect(h[1].action, HistoryAction.create);
    // সদস্য ×২ + মাস শুরু + বাজার তৈরি + বাজার মোছা
    expect(h.length, 5);
  });

  test('settled মাসে লেখা যায় না, reopen করলে যায়', () async {
    await setupMessAndMonth();
    await r.month.settle(messId, monthId, sifat);

    await expectLater(
      r.meal.setMeal(
        messId: messId,
        monthId: monthId,
        date: '2026-10-01',
        memberUid: 'a',
        entry: const MealEntry(l: 1),
        actor: sifat,
      ),
      throwsRepo(RepoErrorCode.monthSettled),
    );
    await expectLater(
      r.bazar.add(
        messId: messId,
        monthId: monthId,
        date: '2026-10-01',
        buyerUid: 'a',
        amountPaisa: 100,
        items: '',
        actor: sifat,
      ),
      throwsRepo(RepoErrorCode.monthSettled),
    );
    await expectLater(
      r.month.reopen(messId, monthId, emon),
      throwsRepo(RepoErrorCode.notAllowed),
    );

    await r.month.reopen(messId, monthId, sifat);
    await r.meal.setMeal(
      messId: messId,
      monthId: monthId,
      date: '2026-10-01',
      memberUid: 'a',
      entry: const MealEntry(l: 1),
      actor: sifat,
    );
  });

  test('ভুল ডেটা ও সদস্য নয় এমন ব্যক্তি আটকানো হয়', () async {
    await setupMessAndMonth();
    const outsider = Actor('z', 'Outsider');

    await expectLater(
      r.meal.setMeal(
        messId: messId,
        monthId: monthId,
        date: '2026-11-01', // অন্য মাস
        memberUid: 'a',
        entry: const MealEntry(l: 1),
        actor: sifat,
      ),
      throwsRepo(RepoErrorCode.invalidData),
    );
    await expectLater(
      r.meal.setMeal(
        messId: messId,
        monthId: monthId,
        date: '2026-10-01',
        memberUid: 'a',
        entry: const MealEntry(l: 2),
        actor: sifat, // টিক ২
      ),
      throwsRepo(RepoErrorCode.invalidData),
    );
    await expectLater(
      r.meal.setMeal(
        messId: messId,
        monthId: monthId,
        date: '2026-10-01',
        memberUid: 'a',
        entry: const MealEntry(l: 1),
        actor: outsider,
      ),
      throwsRepo(RepoErrorCode.notAllowed),
    );
    await expectLater(
      r.bazar.add(
        messId: messId,
        monthId: monthId,
        date: '2026-10-01',
        buyerUid: 'a',
        amountPaisa: 0,
        items: '',
        actor: sifat,
      ),
      throwsRepo(RepoErrorCode.invalidData),
    );
  });

  test('admin: সদস্য বাদ ও admin হস্তান্তর', () async {
    r = MemoryRepositories();
    final mess = await r.mess.createMess(actor: sifat, name: 'টেস্ট');
    await r.mess.joinWithCode(actor: emon, code: mess.inviteCode);

    await expectLater(
      r.mess.removeMember(mess.id, 'a', sifat), // admin নিজেকে বাদ দিতে পারে না
      throwsRepo(RepoErrorCode.invalidData),
    );
    await r.mess.transferAdmin(mess.id, 'b', sifat);
    final m = await r.mess.watchMess(mess.id).first;
    expect(m!.adminUid, 'b');

    await r.mess.removeMember(mess.id, 'a', emon);
    final after = await r.mess.watchMess(mess.id).first;
    expect(after!.memberUids, ['b']);
  });
}
