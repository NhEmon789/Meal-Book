import '../../core/utils/invite_code.dart';
import '../models/app_user.dart';
import '../models/bazar_entry.dart';
import '../models/duty_block.dart';
import '../models/history_entry.dart';
import '../models/meal_day.dart';
import '../models/member.dart';
import '../models/mess.dart';
import '../models/month_doc.dart';
import '../repositories/actor.dart';
import '../repositories/auth_repository.dart';
import '../repositories/bazar_repository.dart';
import '../repositories/history_repository.dart';
import '../repositories/meal_repository.dart';
import '../repositories/mess_repository.dart';
import '../repositories/month_repository.dart';
import '../repositories/repo_exception.dart';
import 'memory_store.dart';

/// সবগুলো fake repository একসাথে (একই store ভাগ করে)।
class MemoryRepositories {
  MemoryRepositories([MemoryStore? store]) : this._(store ?? MemoryStore());

  MemoryRepositories._(this.store)
    : auth = MemoryAuthRepository(store),
      mess = MemoryMessRepository(store),
      month = MemoryMonthRepository(store),
      meal = MemoryMealRepository(store),
      bazar = MemoryBazarRepository(store),
      history = MemoryHistoryRepository(store);

  final MemoryStore store;
  final AuthRepository auth;
  final MessRepository mess;
  final MonthRepository month;
  final MealRepository meal;
  final BazarRepository bazar;
  final HistoryRepository history;
}

RepoException _invalid(String msg) =>
    RepoException(RepoErrorCode.invalidData, msg);

// =====================================================================
class MemoryAuthRepository implements AuthRepository {
  MemoryAuthRepository(this._s, {AppUser? signInAs})
    : _signInAs =
          signInAs ??
          const AppUser(
            uid: 'u1',
            displayName: 'Test User',
            email: 'test@example.com',
          );

  final MemoryStore _s;
  final AppUser _signInAs;

  @override
  AppUser? get currentUser => _s.user;

  @override
  Stream<AppUser?> authStateChanges() => _s.watch<AppUser?>(() => _s.user);

  @override
  Future<AppUser> signInWithGoogle() async {
    final u = _s.users[_signInAs.uid] ?? _signInAs;
    _s.users[u.uid] = u;
    _s.user = u;
    _s.notify();
    return u;
  }

  @override
  Future<void> signOut() async {
    _s.user = null;
    _s.notify();
  }
}

// =====================================================================
class MemoryMessRepository implements MessRepository {
  MemoryMessRepository(this._s);
  final MemoryStore _s;

  @override
  Future<Mess> createMess({required Actor actor, required String name}) async {
    final n = name.trim();
    if (n.isEmpty) throw _invalid('mess name is empty');
    final id = _s.newId('mess');
    final at = _s.now();
    final mess = Mess(
      id: id,
      name: n,
      adminUid: actor.uid,
      inviteCode: generateInviteCode(_s.random),
      memberUids: [actor.uid],
      createdAt: at,
    );
    _s.messes[id] = mess;
    _s.members[id] = {
      actor.uid: Member(uid: actor.uid, name: actor.name, joinedAt: at),
    };
    _s.setUserMess(actor.uid, id);
    _s.addHistory(
      id,
      actor,
      HistoryAction.create,
      HistoryEntity.member,
      actor.uid,
      '',
      after: {'name': actor.name, 'isActive': true},
    );
    _s.notify();
    return mess;
  }

  @override
  Future<Mess> joinWithCode({
    required Actor actor,
    required String code,
  }) async {
    final c = code.trim().toUpperCase();
    final found = _s.messes.values.where((m) => m.inviteCode == c).toList();
    if (found.isEmpty) {
      throw const RepoException(
        RepoErrorCode.invalidCode,
        'invalid invite code',
      );
    }
    final mess = found.first;
    if (mess.memberUids.contains(actor.uid)) {
      _s.setUserMess(actor.uid, mess.id);
      _s.notify();
      return mess;
    }
    final updated = mess.copyWith(memberUids: [...mess.memberUids, actor.uid]);
    _s.messes[mess.id] = updated;
    final old = _s.members[mess.id]?[actor.uid];
    _s.members.putIfAbsent(mess.id, () => <String, Member>{})[actor.uid] =
        old?.copyWith(name: actor.name, isActive: true) ??
        Member(uid: actor.uid, name: actor.name, joinedAt: _s.now());
    _s.setUserMess(actor.uid, mess.id);
    _s.addHistory(
      mess.id,
      actor,
      HistoryAction.create,
      HistoryEntity.member,
      actor.uid,
      '',
      after: {'name': actor.name, 'isActive': true},
    );
    _s.notify();
    return updated;
  }

  @override
  Stream<Mess?> watchMess(String messId) =>
      _s.watch<Mess?>(() => _s.messes[messId]);

  @override
  Stream<List<Member>> watchMembers(String messId) =>
      _s.watch<List<Member>>(() {
        final list = (_s.members[messId] ?? const <String, Member>{}).values
            .toList();
        list.sort((a, b) => a.name.compareTo(b.name));
        return list;
      });

  @override
  Future<String> regenerateInviteCode(String messId, Actor actor) async {
    _s.requireAdmin(messId, actor);
    final code = generateInviteCode(_s.random);
    _s.messes[messId] = _s.mess(messId).copyWith(inviteCode: code);
    _s.notify();
    return code;
  }

  @override
  Future<void> removeMember(String messId, String uid, Actor actor) async {
    _s.requireAdmin(messId, actor);
    final mess = _s.mess(messId);
    if (uid == mess.adminUid) {
      throw _invalid('admin cannot be removed; transfer admin first');
    }
    if (!mess.memberUids.contains(uid)) {
      throw const RepoException(RepoErrorCode.notFound, 'member not found');
    }
    _s.messes[messId] = mess.copyWith(
      memberUids: mess.memberUids.where((u) => u != uid).toList(),
    );
    final m = _s.members[messId]?[uid];
   if (m != null) {
      _s.members[messId]![uid] = m.copyWith(isActive: false);
    }
    _s.addHistory(
      messId,
      actor,
      HistoryAction.delete,
      HistoryEntity.member,
      uid,
      '',
      before: {'isActive': true},
      after: {'isActive': false},
    );
    _s.notify();
  }

  @override
  Future<void> transferAdmin(
    String messId,
    String newAdminUid,
    Actor actor,
  ) async {
    _s.requireAdmin(messId, actor);
    final mess = _s.mess(messId);
    if (!mess.memberUids.contains(newAdminUid)) {
      throw _invalid('new admin must be a member');
    }
    _s.messes[messId] = mess.copyWith(adminUid: newAdminUid);
    _s.addHistory(
      messId,
      actor,
      HistoryAction.update,
      HistoryEntity.member,
      newAdminUid,
      '',
      before: {'adminUid': mess.adminUid},
      after: {'adminUid': newAdminUid},
    );
    _s.notify();
  }
}

// =====================================================================
class MemoryMonthRepository implements MonthRepository {
  MemoryMonthRepository(this._s);
  final MemoryStore _s;

  @override
  Stream<List<MonthDoc>> watchMonths(String messId) =>
      _s.watch<List<MonthDoc>>(() {
        final list = (_s.months[messId] ?? const <String, MonthDoc>{}).values
            .toList();
        list.sort((a, b) => b.id.compareTo(a.id));
        return list;
      });

  @override
  Stream<MonthDoc?> watchMonth(String messId, String monthId) =>
      _s.watch<MonthDoc?>(() => _s.months[messId]?[monthId]);

  @override
  Future<void> startMonth({
    required String messId,
    required MonthDoc month,
    required Actor actor,
  }) async {
    _s.requireAdmin(messId, actor);
    final mess = _s.mess(messId);
    if (_s.months[messId]?.containsKey(month.id) ?? false) {
      throw const RepoException(RepoErrorCode.alreadyExists, 'month exists');
    }
    if (month.participantUids.isEmpty) throw _invalid('no participants');
    if (!month.participantUids.every(mess.memberUids.contains)) {
      throw _invalid('participant is not a mess member');
    }
    final hid = _s.addHistory(
      messId,
      actor,
      HistoryAction.create,
      HistoryEntity.month,
      month.id,
      month.id,
      after: month.toMap(),
    );
    _s.months.putIfAbsent(messId, () => <String, MonthDoc>{})[month.id] = month
        .copyWith(status: MonthStatus.open, lastHistoryId: hid);
    _s.notify();
  }

  @override
  Future<void> updateDuty({
    required String messId,
    required String monthId,
    required List<DutyBlock> blocks,
    required Actor actor,
  }) async {
    _s.requireAdmin(messId, actor);
    final m = _s.requireOpenMonth(messId, monthId);
    final hid = _s.addHistory(
      messId,
      actor,
      HistoryAction.update,
      HistoryEntity.duty,
      monthId,
      monthId,
      before: {'dutyBlocks': m.dutyBlocks.map((b) => b.toMap()).toList()},
      after: {'dutyBlocks': blocks.map((b) => b.toMap()).toList()},
    );
    _s.months[messId]![monthId] = m.copyWith(
      dutyBlocks: blocks,
      lastHistoryId: hid,
    );
    _s.notify();
  }

  @override
  Future<void> updateParticipants({
    required String messId,
    required String monthId,
    required List<String> uids,
    required Actor actor,
  }) async {
    _s.requireAdmin(messId, actor);
    final m = _s.requireOpenMonth(messId, monthId);
    if (uids.isEmpty) throw _invalid('no participants');
    if (!uids.every(_s.mess(messId).memberUids.contains)) {
      throw _invalid('participant is not a mess member');
    }
    final hid = _s.addHistory(
      messId,
      actor,
      HistoryAction.update,
      HistoryEntity.month,
      monthId,
      monthId,
      before: {'participantUids': m.participantUids},
      after: {'participantUids': uids},
    );
    _s.months[messId]![monthId] = m.copyWith(
      participantUids: uids,
      lastHistoryId: hid,
    );
    _s.notify();
  }

  @override
  Future<void> settle(String messId, String monthId, Actor actor) async {
    _s.requireAdmin(messId, actor);
    final m = _s.requireOpenMonth(messId, monthId);
    final hid = _s.addHistory(
      messId,
      actor,
      HistoryAction.update,
      HistoryEntity.month,
      monthId,
      monthId,
      before: {'status': 'open'},
      after: {'status': 'settled'},
    );
    _s.months[messId]![monthId] = m.copyWith(
      status: MonthStatus.settled,
      lastHistoryId: hid,
    );
    _s.notify();
  }

  @override
  Future<void> reopen(String messId, String monthId, Actor actor) async {
    _s.requireAdmin(messId, actor);
    final m = _s.month(messId, monthId);
    if (m.isOpen) throw _invalid('month is already open');
    final hid = _s.addHistory(
      messId,
      actor,
      HistoryAction.update,
      HistoryEntity.month,
      monthId,
      monthId,
      before: {'status': 'settled'},
      after: {'status': 'open'},
    );
    _s.months[messId]![monthId] = m.copyWith(
      status: MonthStatus.open,
      lastHistoryId: hid,
    );
    _s.notify();
  }
}

// =====================================================================
class MemoryMealRepository implements MealRepository {
  MemoryMealRepository(this._s);
  final MemoryStore _s;

  @override
  Stream<List<MealDay>> watchMonthMeals(String messId, String monthId) =>
      _s.watch<List<MealDay>>(() {
        final list =
            (_s.meals[_s.key(messId, monthId)] ?? const <String, MealDay>{})
                .values
                .toList();
        list.sort((a, b) => a.date.compareTo(b.date));
        return list;
      });

  @override
  Future<void> setMeal({
    required String messId,
    required String monthId,
    required String date,
    required String memberUid,
    required MealEntry entry,
    required Actor actor,
  }) async {
    _apply(messId, monthId, date, {memberUid: entry}, actor);
  }

  @override
  Future<void> setAllPresent({
    required String messId,
    required String monthId,
    required String date,
    required List<String> uids,
    required Actor actor,
  }) async {
    final existing =
        _s.meals[_s.key(messId, monthId)]?[date]?.entries ??
        const <String, MealEntry>{};
    final changes = {
      for (final u in uids)
        u: (existing[u] ?? const MealEntry()).copyWith(l: 1, d: 1),
    };
    _apply(messId, monthId, date, changes, actor);
  }

  void _apply(
    String messId,
    String monthId,
    String date,
    Map<String, MealEntry> changes,
    Actor actor,
  ) {
    _s.requireMember(messId, actor);
    final month = _s.requireOpenMonth(messId, monthId);
    if (date.length != 10 || !date.startsWith('$monthId-')) {
      throw _invalid('date is outside the month');
    }
    if (changes.isEmpty) return;
    for (final e in changes.entries) {
      if (!month.participantUids.contains(e.key)) {
        throw _invalid('not a participant of this month');
      }
      final v = e.value;
      final tickOk = (v.l == 0 || v.l == 1) && (v.d == 0 || v.d == 1);
      if (!tickOk || v.lg < 0 || v.dg < 0){
        throw _invalid('invalid meal values');
      }
    }

    final days = _s.meals.putIfAbsent(
      _s.key(messId, monthId),
      () => <String, MealDay>{},
    );
    final existed = days.containsKey(date);
    final day = days[date] ?? MealDay(date: date);
    final entries = Map<String, MealEntry>.from(day.entries);
    final before = <String, dynamic>{};
    final after = <String, dynamic>{};
    changes.forEach((uid, e) {
      before[uid] = (day.entries[uid] ?? const MealEntry()).toMap();
      after[uid] = e.toMap();
      entries[uid] = e;
    });
    final hid = _s.addHistory(
      messId,
      actor,
      existed ? HistoryAction.update : HistoryAction.create,
      HistoryEntity.meal,
      date,
      monthId,
      before: before,
      after: after,
    );
    days[date] = MealDay(date: date, entries: entries, lastHistoryId: hid);
    _s.notify();
  }
}

// =====================================================================
class MemoryBazarRepository implements BazarRepository {
  MemoryBazarRepository(this._s);
  final MemoryStore _s;

  static Map<String, dynamic> _snap(BazarEntry e) => {
    'date': e.date,
    'buyerUid': e.buyerUid,
    'amountPaisa': e.amountPaisa,
    'items': e.items,
    'deleted': e.deleted,
  };

  void _validate(MonthDoc month, String date, String buyerUid, int amount) {
    if (date.length != 10 || !date.startsWith('${month.id}-')) {
      throw _invalid('date is outside the month');
    }
    if (!month.participantUids.contains(buyerUid)) {
      throw _invalid('buyer is not a participant of this month');
    }
    if (amount <= 0) throw _invalid('amount must be positive');
  }

  BazarEntry _find(String messId, String monthId, String id) =>
      _s.bazar[_s.key(messId, monthId)]?[id] ??
      (throw const RepoException(
        RepoErrorCode.notFound,
        'bazar entry not found',
      ));

  @override
  Stream<List<BazarEntry>> watchBazar(String messId, String monthId) =>
      _s.watch<List<BazarEntry>>(() {
        final list =
            (_s.bazar[_s.key(messId, monthId)] ?? const <String, BazarEntry>{})
                .values
                .toList();
        list.sort((a, b) {
          final c = b.date.compareTo(a.date);
          return c != 0 ? c : b.id.compareTo(a.id);
        });
        return list;
      });

  @override
  Future<BazarEntry> add({
    required String messId,
    required String monthId,
    required String date,
    required String buyerUid,
    required int amountPaisa,
    required String items,
    required Actor actor,
  }) async {
    _s.requireMember(messId, actor);
    final month = _s.requireOpenMonth(messId, monthId);
    _validate(month, date, buyerUid, amountPaisa);
    final id = _s.newId('b');
    final at = _s.now();
    final base = BazarEntry(
      id: id,
      date: date,
      buyerUid: buyerUid,
      amountPaisa: amountPaisa,
      items: items.trim(),
      createdBy: actor.uid,
      createdAt: at,
    );
    final hid = _s.addHistory(
      messId,
      actor,
      HistoryAction.create,
      HistoryEntity.bazar,
      id,
      monthId,
      after: _snap(base),
    );
    final entry = base.copyWith(lastHistoryId: hid);
    _s.bazar.putIfAbsent(
      _s.key(messId, monthId),
      () => <String, BazarEntry>{},
    )[id] = entry;
    _s.notify();
    return entry;
  }

  @override
  Future<void> update({
    required String messId,
    required String monthId,
    required BazarEntry entry,
    required Actor actor,
  }) async {
    _s.requireMember(messId, actor);
    final month = _s.requireOpenMonth(messId, monthId);
    final old = _find(messId, monthId, entry.id);
    _validate(month, entry.date, entry.buyerUid, entry.amountPaisa);
    final next = old.copyWith(
      date: entry.date,
      buyerUid: entry.buyerUid,
      amountPaisa: entry.amountPaisa,
      items: entry.items.trim(),
      updatedBy: actor.uid,
      updatedAt: _s.now(),
    );
    final hid = _s.addHistory(
      messId,
      actor,
      HistoryAction.update,
      HistoryEntity.bazar,
      old.id,
      monthId,
      before: _snap(old),
      after: _snap(next),
    );
    _s.bazar[_s.key(messId, monthId)]![old.id] = next.copyWith(
      lastHistoryId: hid,
    );
    _s.notify();
  }

  @override
  Future<void> softDelete(
    String messId,
    String monthId,
    String id,
    Actor actor,
  ) => _setDeleted(messId, monthId, id, actor, true);

  @override
  Future<void> restore(String messId, String monthId, String id, Actor actor) =>
      _setDeleted(messId, monthId, id, actor, false);

  Future<void> _setDeleted(
    String messId,
    String monthId,
    String id,
    Actor actor,
    bool deleted,
  ) async {
    _s.requireMember(messId, actor);
    _s.requireOpenMonth(messId, monthId);
    final old = _find(messId, monthId, id);
    if (old.deleted == deleted) return;
    final next = old.copyWith(
      deleted: deleted,
      updatedBy: actor.uid,
      updatedAt: _s.now(),
    );
    final hid = _s.addHistory(
      messId,
      actor,
      deleted ? HistoryAction.delete : HistoryAction.restore,
      HistoryEntity.bazar,
      id,
      monthId,
      before: _snap(old),
      after: _snap(next),
    );
    _s.bazar[_s.key(messId, monthId)]![id] = next.copyWith(lastHistoryId: hid);
    _s.notify();
  }
}

// =====================================================================
class MemoryHistoryRepository implements HistoryRepository {
  MemoryHistoryRepository(this._s);
  final MemoryStore _s;

  @override
  Stream<List<HistoryEntry>> watchHistory(String messId, {int limit = 200}) =>
      _s.watch<List<HistoryEntry>>(() {
        final all = _s.history[messId] ?? const <HistoryEntry>[];
        return all.reversed.take(limit).toList();
      });
}
