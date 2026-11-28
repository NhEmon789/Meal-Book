import 'package:flutter_test/flutter_test.dart';
import 'package:mealmanagement/core/utils/duty_utils.dart';
import 'package:mealmanagement/data/memory/memory_repositories.dart';
import 'package:mealmanagement/data/models/bazar_entry.dart';
import 'package:mealmanagement/data/models/history_entry.dart';
import 'package:mealmanagement/data/models/meal_day.dart';
import 'package:mealmanagement/data/models/month_doc.dart';
import 'package:mealmanagement/data/repositories/actor.dart';
import 'package:mealmanagement/data/repositories/repo_exception.dart';

import '../helpers/memory_fixture.dart';

Future<void> meal(Fixture fx, String date, String uid, MealEntry e,
        {Actor actor = admin, String month = kMonth}) =>
    fx.repos.meal.setMeal(
      messId: fx.messId,
      monthId: month,
      date: date,
      memberUid: uid,
      entry: e,
      actor: actor,
    );

Future<BazarEntry> addBazar(Fixture fx,
        {String date = '2026-11-02',
        String? buyer,
        int paisa = 50000,
        String items = 'rice',
        Actor actor = admin}) =>
    fx.repos.bazar.add(
      messId: fx.messId,
      monthId: kMonth,
      date: date,
      buyerUid: buyer ?? bob.uid,
      amountPaisa: paisa,
      items: items,
      actor: actor,
    );

void main() {
  group('auth', () {
    test('sign in and out', () async {
      final repos = MemoryRepositories();
      expect(repos.auth.currentUser, isNull);
      final u = await repos.auth.signInWithGoogle();
      expect(repos.auth.currentUser?.uid, u.uid);
      expect((await repos.auth.authStateChanges().first)?.uid, u.uid);
      await repos.auth.signOut();
      expect(repos.auth.currentUser, isNull);
      expect(await repos.auth.authStateChanges().first, isNull);
    });
  });

  group('mess', () {
    test('create: creator is admin, member and first in history', () async {
      final repos = MemoryRepositories();
      final mess = await repos.mess.createMess(actor: admin, name: '  My Mess ');
      expect(mess.name, 'My Mess');
      expect(mess.adminUid, admin.uid);
      expect(mess.memberUids, [admin.uid]);
      expect(mess.inviteCode, isNotEmpty);
      final h = await repos.history.watchHistory(mess.id).first;
      expect(h.single.entity, HistoryEntity.member);
      expect(h.single.action, HistoryAction.create);
    });

    test('empty name is rejected', () async {
      final repos = MemoryRepositories();
      expect(repos.mess.createMess(actor: admin, name: '   '),
          throwsRepo(RepoErrorCode.invalidData));
    });

    test('join: code is case-insensitive and joining twice adds nobody', () async {
      final fx = await buildFixture(withMonth: false);
      final again = await fx.repos.mess.joinWithCode(
          actor: bob, code: fx.inviteCode.toLowerCase());
      expect(again.memberUids.where((u) => u == bob.uid).length, 1);
      expect(again.memberUids.length, 3);
    });

    test('join with a wrong code fails', () async {
      final fx = await buildFixture(withMonth: false);
      expect(fx.repos.mess.joinWithCode(actor: outsider, code: 'NOPE00'),
          throwsRepo(RepoErrorCode.invalidCode));
    });

    test('regenerated code replaces the old one (admin only)', () async {
      final fx = await buildFixture(withMonth: false);
      expect(fx.repos.mess.regenerateInviteCode(fx.messId, bob),
          throwsRepo(RepoErrorCode.notAllowed));
      final code = await fx.repos.mess.regenerateInviteCode(fx.messId, admin);
      expect(code, isNot(fx.inviteCode));
      expect(fx.repos.mess.joinWithCode(actor: outsider, code: fx.inviteCode),
          throwsRepo(RepoErrorCode.invalidCode));
      final m = await fx.repos.mess.joinWithCode(actor: outsider, code: code);
      expect(m.memberUids, contains(outsider.uid));
    });

    test('remove member: admin only, not the admin, then can rejoin', () async {
      final fx = await buildFixture(withMonth: false);
      expect(fx.repos.mess.removeMember(fx.messId, carol.uid, bob),
          throwsRepo(RepoErrorCode.notAllowed));
      expect(fx.repos.mess.removeMember(fx.messId, admin.uid, admin),
          throwsRepo(RepoErrorCode.invalidData));
      expect(fx.repos.mess.removeMember(fx.messId, 'nobody', admin),
          throwsRepo(RepoErrorCode.notFound));

      await fx.repos.mess.removeMember(fx.messId, carol.uid, admin);
      final mess = await fx.repos.mess.watchMess(fx.messId).first;
      expect(mess!.memberUids, isNot(contains(carol.uid)));
      final members = await fx.repos.mess.watchMembers(fx.messId).first;
      expect(members.firstWhere((m) => m.uid == carol.uid).isActive, isFalse);

      await fx.repos.mess.joinWithCode(actor: carol, code: fx.inviteCode);
      final back = await fx.repos.mess.watchMembers(fx.messId).first;
      expect(back.firstWhere((m) => m.uid == carol.uid).isActive, isTrue);
    });

    test('a removed member can no longer write', () async {
      final fx = await buildFixture();
      await fx.repos.mess.removeMember(fx.messId, bob.uid, admin);
      expect(meal(fx, '2026-11-03', bob.uid, const MealEntry(l: 1), actor: bob),
          throwsRepo(RepoErrorCode.notAllowed));
    });

    test('transfer admin: new admin must be a member; old admin loses power', () async {
      final fx = await buildFixture(withMonth: false);
      expect(fx.repos.mess.transferAdmin(fx.messId, outsider.uid, admin),
          throwsRepo(RepoErrorCode.invalidData));
      expect(fx.repos.mess.transferAdmin(fx.messId, bob.uid, carol),
          throwsRepo(RepoErrorCode.notAllowed));

      await fx.repos.mess.transferAdmin(fx.messId, bob.uid, admin);
      expect((await fx.repos.mess.watchMess(fx.messId).first)!.adminUid, bob.uid);
      expect(fx.repos.mess.regenerateInviteCode(fx.messId, admin),
          throwsRepo(RepoErrorCode.notAllowed));
      await fx.repos.mess.regenerateInviteCode(fx.messId, bob);
    });

    test('members list is sorted by name', () async {
      final fx = await buildFixture(withMonth: false);
      final names = (await fx.repos.mess.watchMembers(fx.messId).first)
          .map((m) => m.name)
          .toList();
      expect(names, ['Admin', 'Bob', 'Carol']);
    });
  });

  group('month', () {
    MonthDoc newMonth(String id, List<String> uids) => MonthDoc(
          id: id,
          startDate: DateTime.utc(2026, 12, 1),
          endDate: DateTime.utc(2026, 12, 31),
          participantUids: uids,
        );

    test('start: admin only, no duplicates, participants must be members', () async {
      final fx = await buildFixture();
      expect(
          fx.repos.month.startMonth(
              messId: fx.messId, month: newMonth('2026-12', [bob.uid]), actor: bob),
          throwsRepo(RepoErrorCode.notAllowed));
      expect(
          fx.repos.month.startMonth(
              messId: fx.messId, month: newMonth(kMonth, [bob.uid]), actor: admin),
          throwsRepo(RepoErrorCode.alreadyExists));
      expect(
          fx.repos.month.startMonth(
              messId: fx.messId, month: newMonth('2026-12', const []), actor: admin),
          throwsRepo(RepoErrorCode.invalidData));
      expect(
          fx.repos.month.startMonth(
              messId: fx.messId,
              month: newMonth('2026-12', [outsider.uid]),
              actor: admin),
          throwsRepo(RepoErrorCode.invalidData));

      await fx.repos.month.startMonth(
          messId: fx.messId, month: newMonth('2026-12', [bob.uid]), actor: admin);
      final months = await fx.repos.month.watchMonths(fx.messId).first;
      expect(months.map((m) => m.id), ['2026-12', '2026-11']); // newest first
    });

    test('settle blocks every write; reopen unblocks', () async {
      final fx = await buildFixture();
      await fx.repos.month.settle(fx.messId, kMonth, admin);
      expect((await fx.month())!.isOpen, isFalse);

      expect(meal(fx, '2026-11-03', bob.uid, const MealEntry(l: 1)),
          throwsRepo(RepoErrorCode.monthSettled));
      expect(addBazar(fx), throwsRepo(RepoErrorCode.monthSettled));
      expect(fx.repos.month.settle(fx.messId, kMonth, admin),
          throwsRepo(RepoErrorCode.monthSettled));
      expect(
          fx.repos.month.updateDuty(
              messId: fx.messId, monthId: kMonth, blocks: const [], actor: admin),
          throwsRepo(RepoErrorCode.monthSettled));

      await fx.repos.month.reopen(fx.messId, kMonth, admin);
      await meal(fx, '2026-11-03', bob.uid, const MealEntry(l: 1));
      expect((await fx.meals()).single.entries[bob.uid]!.l, 1);
    });

    test('settle / reopen are admin only; reopening an open month is invalid', () async {
      final fx = await buildFixture();
      expect(fx.repos.month.settle(fx.messId, kMonth, bob),
          throwsRepo(RepoErrorCode.notAllowed));
      expect(fx.repos.month.reopen(fx.messId, kMonth, admin),
          throwsRepo(RepoErrorCode.invalidData));
      await fx.repos.month.settle(fx.messId, kMonth, admin);
      expect(fx.repos.month.reopen(fx.messId, kMonth, bob),
          throwsRepo(RepoErrorCode.notAllowed));
    });

    test('settle writes a before/after history entry', () async {
      final fx = await buildFixture();
      await fx.repos.month.settle(fx.messId, kMonth, admin);
      final h = (await fx.history()).first;
      expect(h.entity, HistoryEntity.month);
      expect(h.action, HistoryAction.update);
      expect(h.before['status'], 'open');
      expect(h.after['status'], 'settled');
    });

    test('participants: admin only, not empty, members only', () async {
      final fx = await buildFixture();
      expect(
          fx.repos.month.updateParticipants(
              messId: fx.messId, monthId: kMonth, uids: [admin.uid], actor: bob),
          throwsRepo(RepoErrorCode.notAllowed));
      expect(
          fx.repos.month.updateParticipants(
              messId: fx.messId, monthId: kMonth, uids: const [], actor: admin),
          throwsRepo(RepoErrorCode.invalidData));
      expect(
          fx.repos.month.updateParticipants(
              messId: fx.messId, monthId: kMonth, uids: [outsider.uid], actor: admin),
          throwsRepo(RepoErrorCode.invalidData));

      await fx.repos.month.updateParticipants(
          messId: fx.messId,
          monthId: kMonth,
          uids: [admin.uid, bob.uid, carol.uid],
          actor: admin);
      expect((await fx.month())!.participantUids, [admin.uid, bob.uid, carol.uid]);
    });

    test('duty: admin only, history keeps before and after', () async {
      final fx = await buildFixture();
      final blocks = toBlocks(splitDuty(monthId: kMonth, uids: [bob.uid]));
      expect(
          fx.repos.month.updateDuty(
              messId: fx.messId, monthId: kMonth, blocks: blocks, actor: bob),
          throwsRepo(RepoErrorCode.notAllowed));

      await fx.repos.month.updateDuty(
          messId: fx.messId, monthId: kMonth, blocks: blocks, actor: admin);
      final m = (await fx.month())!;
      expect(dutyUidFor(m, '2026-11-30'), bob.uid);
      final h = (await fx.history()).first;
      expect(h.entity, HistoryEntity.duty);
      expect(h.before.containsKey('dutyBlocks'), isTrue);
      expect(h.after.containsKey('dutyBlocks'), isTrue);
    });

    test('unknown month', () async {
      final fx = await buildFixture();
      expect(fx.repos.month.settle(fx.messId, '2030-01', admin),
          throwsRepo(RepoErrorCode.notFound));
      expect(await fx.month('2030-01'), isNull);
    });
  });

  group('meals', () {
    test('first write creates the day, second updates it, each logged', () async {
      final fx = await buildFixture();
      final base = (await fx.history()).length;

      await meal(fx, '2026-11-05', bob.uid, const MealEntry(l: 1, d: 1), actor: bob);
      var h = await fx.history();
      expect(h.length, base + 1);
      expect(h.first.entity, HistoryEntity.meal);
      expect(h.first.action, HistoryAction.create);
      expect(h.first.entityId, '2026-11-05');
      expect(h.first.monthId, kMonth);
      expect(h.first.actorUid, bob.uid);
      expect(h.first.actorName, 'Bob');
      expect(h.first.ts, DateTime(2026, 11, 15, 10));
      expect(h.first.after[bob.uid],
          {'l': 1, 'lg': 0, 'd': 1, 'dg': 0});

      await meal(fx, '2026-11-05', bob.uid, const MealEntry(l: 1, lg: 2, d: 0));
      h = await fx.history();
      expect(h.first.action, HistoryAction.update);
      expect(h.first.before[bob.uid], {'l': 1, 'lg': 0, 'd': 1, 'dg': 0});
      expect(h.first.after[bob.uid], {'l': 1, 'lg': 2, 'd': 0, 'dg': 0});

      final day = (await fx.meals()).single;
      expect(day.date, '2026-11-05');
      expect(day.entries[bob.uid]!.lg, 2);
      expect(day.lastHistoryId, h.first.id);
    });

    test('any member can edit any member and any date', () async {
      final fx = await buildFixture();
      await meal(fx, '2026-11-20', admin.uid, const MealEntry(l: 1), actor: bob);
      await meal(fx, '2026-11-01', bob.uid, const MealEntry(d: 1), actor: admin);
      expect((await fx.meals()).map((d) => d.date), ['2026-11-01', '2026-11-20']);
    });

    test('invalid values and places are rejected', () async {
      final fx = await buildFixture();
      expect(meal(fx, '2026-11-05', bob.uid, const MealEntry(l: 2)),
          throwsRepo(RepoErrorCode.invalidData));
      expect(meal(fx, '2026-11-05', bob.uid, const MealEntry(d: -1)),
          throwsRepo(RepoErrorCode.invalidData));
      expect(meal(fx, '2026-11-05', bob.uid, const MealEntry(lg: -1)),
          throwsRepo(RepoErrorCode.invalidData));
      expect(meal(fx, '2026-12-01', bob.uid, const MealEntry(l: 1)),
          throwsRepo(RepoErrorCode.invalidData)); // outside the month
      expect(meal(fx, '2026-11-05', carol.uid, const MealEntry(l: 1)),
          throwsRepo(RepoErrorCode.invalidData)); // not a participant
      expect(meal(fx, '2026-11-05', bob.uid, const MealEntry(l: 1), actor: outsider),
          throwsRepo(RepoErrorCode.notAllowed));
      expect(meal(fx, '2030-01-05', bob.uid, const MealEntry(l: 1), month: '2030-01'),
          throwsRepo(RepoErrorCode.notFound));
      expect(await fx.meals(), isEmpty);
    });

    test('rejected writes leave no history behind', () async {
      final fx = await buildFixture();
      final base = (await fx.history()).length;
      try {
        await meal(fx, '2026-11-05', bob.uid, const MealEntry(l: 9));
      } on RepoException {
        // expected
      }
      expect((await fx.history()).length, base);
    });

    test('"all present" ticks lunch+dinner and keeps guest counts', () async {
      final fx = await buildFixture();
      await meal(fx, '2026-11-07', bob.uid, const MealEntry(lg: 2, dg: 1));
      await fx.repos.meal.setAllPresent(
        messId: fx.messId,
        monthId: kMonth,
        date: '2026-11-07',
        uids: [admin.uid, bob.uid],
        actor: admin,
      );
      final e = (await fx.meals()).single.entries;
      expect(e[admin.uid]!.total, 2);
      expect([e[bob.uid]!.l, e[bob.uid]!.d, e[bob.uid]!.lg, e[bob.uid]!.dg],
          [1, 1, 2, 1]);
    });

    test('"all present" with nobody writes nothing', () async {
      final fx = await buildFixture();
      final base = (await fx.history()).length;
      await fx.repos.meal.setAllPresent(
          messId: fx.messId, monthId: kMonth, date: '2026-11-07', uids: const [], actor: admin);
      expect((await fx.history()).length, base);
      expect(await fx.meals(), isEmpty);
    });

    test('the meals stream emits on every change', () async {
      final fx = await buildFixture();
      final counts = fx.repos.meal
          .watchMonthMeals(fx.messId, kMonth)
          .map((d) => d.length)
          .take(3)
          .toList();
      await meal(fx, '2026-11-01', bob.uid, const MealEntry(l: 1));
      await meal(fx, '2026-11-02', bob.uid, const MealEntry(l: 1));
      expect(await counts, [0, 1, 2]);
    });
  });

  group('bazar', () {
    test('add trims the text, stores integer paisa and logs it', () async {
      final fx = await buildFixture();
      final e = await addBazar(fx, items: '  rice  ', paisa: 123456);
      expect(e.items, 'rice');
      expect(e.amountPaisa, 123456);
      expect(e.deleted, isFalse);
      expect(e.createdBy, admin.uid);
      final h = (await fx.history()).first;
      expect(h.entity, HistoryEntity.bazar);
      expect(h.action, HistoryAction.create);
      expect(h.after['amountPaisa'], 123456);
      expect(h.after['buyerUid'], bob.uid);
    });

    test('validation', () async {
      final fx = await buildFixture();
      expect(addBazar(fx, paisa: 0), throwsRepo(RepoErrorCode.invalidData));
      expect(addBazar(fx, paisa: -5), throwsRepo(RepoErrorCode.invalidData));
      expect(addBazar(fx, buyer: carol.uid), throwsRepo(RepoErrorCode.invalidData));
      expect(addBazar(fx, date: '2026-12-03'), throwsRepo(RepoErrorCode.invalidData));
      expect(addBazar(fx, actor: outsider), throwsRepo(RepoErrorCode.notAllowed));
      expect(await fx.bazar(), isEmpty);
    });

    test('list is newest date first', () async {
      final fx = await buildFixture();
      await addBazar(fx, date: '2026-11-02');
      await addBazar(fx, date: '2026-11-09');
      await addBazar(fx, date: '2026-11-05');
      expect((await fx.bazar()).map((e) => e.date),
          ['2026-11-09', '2026-11-05', '2026-11-02']);
    });

    test('update logs before and after, unknown id is not found', () async {
      final fx = await buildFixture();
      final e = await addBazar(fx, paisa: 50000);
      await fx.repos.bazar.update(
        messId: fx.messId,
        monthId: kMonth,
        entry: e.copyWith(amountPaisa: 75000, items: 'fish'),
        actor: bob,
      );
      final now = (await fx.bazar()).single;
      expect(now.amountPaisa, 75000);
      expect(now.items, 'fish');
      expect(now.updatedBy, bob.uid);
      final h = (await fx.history()).first;
      expect(h.action, HistoryAction.update);
      expect(h.before['amountPaisa'], 50000);
      expect(h.after['amountPaisa'], 75000);

      expect(
          fx.repos.bazar.update(
            messId: fx.messId,
            monthId: kMonth,
            entry: BazarEntry(
              id: 'nope',
              date: '2026-11-02',
              buyerUid: bob.uid,
              amountPaisa: 100,
              items: '',
              createdBy: bob.uid,
              createdAt: DateTime(2026, 11, 2),
            ),
            actor: admin,
          ),
          throwsRepo(RepoErrorCode.notFound));
    });

    test('soft delete keeps the row, restore brings it back, both logged', () async {
      final fx = await buildFixture();
      final e = await addBazar(fx);
      await fx.repos.bazar.softDelete(fx.messId, kMonth, e.id, bob);
      expect((await fx.bazar()).single.deleted, isTrue);
      expect((await fx.history()).first.action, HistoryAction.delete);

      final base = (await fx.history()).length;
      await fx.repos.bazar.softDelete(fx.messId, kMonth, e.id, bob);
      expect((await fx.history()).length, base, reason: 'no-op writes no history');

      await fx.repos.bazar.restore(fx.messId, kMonth, e.id, admin);
      expect((await fx.bazar()).single.deleted, isFalse);
      expect((await fx.history()).first.action, HistoryAction.restore);
    });

    test('delete / restore of an unknown id', () async {
      final fx = await buildFixture();
      expect(fx.repos.bazar.softDelete(fx.messId, kMonth, 'nope', admin),
          throwsRepo(RepoErrorCode.notFound));
    });
  });

  group('history', () {
    test('is newest first and never loses entries', () async {
      final fx = await buildFixture();
      await meal(fx, '2026-11-01', bob.uid, const MealEntry(l: 1));
      await addBazar(fx);
      await fx.repos.month.settle(fx.messId, kMonth, admin);
      final h = await fx.history();
      expect(h.take(3).map((x) => x.entity),
          [HistoryEntity.month, HistoryEntity.bazar, HistoryEntity.meal]);
      expect(h.map((x) => x.id).toSet().length, h.length, reason: 'unique ids');
    });

    test('limit', () async {
      final fx = await buildFixture();
      for (var d = 1; d <= 5; d++) {
        await meal(fx, '2026-11-0$d', bob.uid, const MealEntry(l: 1));
      }
      final h = await fx.repos.history.watchHistory(fx.messId, limit: 3).first;
      expect(h.length, 3);
    });
  });
}
