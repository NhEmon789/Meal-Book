import 'dart:async';
import 'dart:math';

import '../models/app_user.dart';
import '../models/bazar_entry.dart';
import '../models/history_entry.dart';
import '../models/meal_day.dart';
import '../models/member.dart';
import '../models/mess.dart';
import '../models/month_doc.dart';
import '../repositories/actor.dart';
import '../repositories/repo_exception.dart';

/// Firebase ছাড়া সব ডেটা মেমরিতে রাখে। টেস্ট ও UI-র প্রাথমিক ডেভেলপমেন্টের জন্য।
class MemoryStore {
  MemoryStore({DateTime Function()? now, Random? random})
    : now = now ?? DateTime.now,
      random = random ?? Random();

  final DateTime Function() now;
  final Random random;
  int _seq = 0;

  final StreamController<void> _changes = StreamController<void>.broadcast();

  AppUser? user;
  final Map<String, AppUser> users = {};
  final Map<String, Mess> messes = {};
  final Map<String, Map<String, Member>> members = {}; // messId -> uid
  final Map<String, Map<String, MonthDoc>> months = {}; // messId -> monthId
  final Map<String, Map<String, MealDay>> meals =
      {}; // "messId|monthId" -> date
  final Map<String, Map<String, BazarEntry>> bazar =
      {}; // "messId|monthId" -> id
  final Map<String, List<HistoryEntry>> history = {}; // messId

  String newId(String prefix) => '$prefix${++_seq}';
  String key(String messId, String monthId) => '$messId|$monthId';

  void notify() => _changes.add(null);

  /// সাবস্ক্রাইব করামাত্র বর্তমান মান দেয়, পরে প্রতিটি পরিবর্তনে আবার দেয়।
  Stream<T> watch<T>(T Function() read) {
    late StreamController<T> controller;
    StreamSubscription<void>? sub;
    controller = StreamController<T>(
      onListen: () {
        controller.add(read());
        sub = _changes.stream.listen((_) => controller.add(read()));
      },
      onCancel: () => sub?.cancel(),
    );
    return controller.stream;
  }

  // ---------- যাচাই হেল্পার ----------
  Mess mess(String messId) =>
      messes[messId] ??
      (throw const RepoException(RepoErrorCode.notFound, 'mess not found'));

  void requireAdmin(String messId, Actor actor) {
    if (mess(messId).adminUid != actor.uid) {
      throw const RepoException(RepoErrorCode.notAllowed, 'admin only');
    }
  }

  void requireMember(String messId, Actor actor) {
    if (!mess(messId).memberUids.contains(actor.uid)) {
      throw const RepoException(RepoErrorCode.notAllowed, 'not a member');
    }
  }

  MonthDoc month(String messId, String monthId) {
    mess(messId);
    return months[messId]?[monthId] ??
        (throw const RepoException(RepoErrorCode.notFound, 'month not found'));
  }

  MonthDoc requireOpenMonth(String messId, String monthId) {
    final m = month(messId, monthId);
    if (!m.isOpen) {
      throw const RepoException(RepoErrorCode.monthSettled, 'month is settled');
    }
    return m;
  }

  /// history ডক যোগ করে ও তার আইডি ফেরত দেয় (lastHistoryId-এর জন্য)।
  String addHistory(
    String messId,
    Actor actor,
    HistoryAction action,
    HistoryEntity entity,
    String entityId,
    String monthId, {
    Map<String, dynamic> before = const {},
    Map<String, dynamic> after = const {},
  }) {
    final id = newId('h');
    history
        .putIfAbsent(messId, () => <HistoryEntry>[])
        .add(
          HistoryEntry(
            id: id,
            ts: now(),
            actorUid: actor.uid,
            actorName: actor.name,
            action: action,
            entity: entity,
            entityId: entityId,
            monthId: monthId,
            before: before,
            after: after,
          ),
        );
    return id;
  }

  void setUserMess(String uid, String messId) {
    final base = users[uid] ?? (user?.uid == uid ? user : null);
    if (base == null) return;
    final u = AppUser(
      uid: base.uid,
      displayName: base.displayName,
      email: base.email,
      photoUrl: base.photoUrl,
      messId: messId,
    );
    users[uid] = u;
    if (user?.uid == uid) user = u;
  }
}
