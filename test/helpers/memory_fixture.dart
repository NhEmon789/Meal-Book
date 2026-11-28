import 'package:flutter_test/flutter_test.dart';
import 'package:mealmanagement/core/utils/duty_utils.dart';
import 'package:mealmanagement/data/memory/memory_repositories.dart';
import 'package:mealmanagement/data/memory/memory_store.dart';
import 'package:mealmanagement/data/models/bazar_entry.dart';
import 'package:mealmanagement/data/models/history_entry.dart';
import 'package:mealmanagement/data/models/meal_day.dart';
import 'package:mealmanagement/data/models/month_doc.dart';
import 'package:mealmanagement/data/repositories/actor.dart';
import 'package:mealmanagement/data/repositories/repo_exception.dart';

const admin = Actor('u_admin', 'Admin');
const bob = Actor('u_bob', 'Bob');

/// Mess member, but NOT a participant of the month.
const carol = Actor('u_carol', 'Carol');

/// Not a member of the mess at all.
const outsider = Actor('u_out', 'Outsider');

const kMonth = '2026-11';

Matcher throwsRepo(RepoErrorCode code) =>
    throwsA(isA<RepoException>().having((e) => e.code, 'code', code));

class Fixture {
  Fixture(this.repos, this.messId, this.inviteCode);
  final MemoryRepositories repos;
  final String messId;
  final String inviteCode;

  Future<List<HistoryEntry>> history() =>
      repos.history.watchHistory(messId).first;
  Future<List<MealDay>> meals([String month = kMonth]) =>
      repos.meal.watchMonthMeals(messId, month).first;
  Future<List<BazarEntry>> bazar([String month = kMonth]) =>
      repos.bazar.watchBazar(messId, month).first;
  Future<MonthDoc?> month([String month = kMonth]) =>
      repos.month.watchMonth(messId, month).first;
}

/// admin (mess admin), bob and carol are members.
/// The month 2026-11 has admin + bob as participants.
Future<Fixture> buildFixture({bool withMonth = true}) async {
  final repos = MemoryRepositories(
    MemoryStore(now: () => DateTime(2026, 11, 15, 10)),
  );
  final mess = await repos.mess.createMess(actor: admin, name: 'Test Mess');
  await repos.mess.joinWithCode(actor: bob, code: mess.inviteCode);
  await repos.mess.joinWithCode(actor: carol, code: mess.inviteCode);
  if (withMonth) {
    await repos.month.startMonth(
      messId: mess.id,
      month: MonthDoc(
        id: kMonth,
        startDate: DateTime.utc(2026, 11, 1),
        endDate: DateTime.utc(2026, 11, 30),
        participantUids: [admin.uid, bob.uid],
        dutyBlocks: toBlocks(
          splitDuty(monthId: kMonth, uids: [admin.uid, bob.uid]),
        ),
      ),
      actor: admin,
    );
  }
  return Fixture(repos, mess.id, mess.inviteCode);
}
