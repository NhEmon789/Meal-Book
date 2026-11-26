import '../../data/models/bazar_entry.dart';
import '../../data/models/meal_day.dart';

class MemberSummary {
  const MemberSummary(this.uid, this.meals, this.costPaisa, this.spentPaisa);
  final String uid;
  final int meals;
  final int costPaisa;
  final int spentPaisa;
  int get net => spentPaisa - costPaisa;
}

class SettleTransfer {
  const SettleTransfer(this.fromUid, this.toUid, this.amountPaisa);
  final String fromUid;
  final String toUid;
  final int amountPaisa;
}

class MonthSummary {
  const MonthSummary({
    required this.totalMeals,
    required this.totalBazarPaisa,
    required this.members,
    required this.transfers,
  });
  final int totalMeals;
  final int totalBazarPaisa;
  final List<MemberSummary> members;
  final List<SettleTransfer> transfers;

  /// শুধু দেখানোর জন্য (টাকায়)। হিসাবে ব্যবহার হয় না।
  double get rateTaka =>
      totalMeals == 0 ? 0 : totalBazarPaisa / totalMeals / 100;

  MemberSummary? of(String uid) {
    for (final m in members) {
      if (m.uid == uid) return m;
    }
    return null;
  }
}

MonthSummary computeSummary({
  required List<String> participants,
  required List<MealDay> days,
  required List<BazarEntry> bazar,
}) {
  final meals = {for (final u in participants) u: 0};
  for (final d in days) {
    for (final e in d.entries.entries) {
      if (meals.containsKey(e.key)){
        meals[e.key] = meals[e.key]! + e.value.total;
      }
    }
  }

  final spent = {for (final u in participants) u: 0};
  var totalBazar = 0;
  for (final b in bazar) {
    if (b.deleted) continue;
    totalBazar += b.amountPaisa;
    spent[b.buyerUid] = (spent[b.buyerUid] ?? 0) + b.amountPaisa;
  }
  final totalMeals = meals.values.fold<int>(0, (a, b) => a + b);

  // largest-remainder: যোগফল ঠিক totalBazar হয়
  final cost = {for (final u in participants) u: 0};
  if (totalMeals > 0 && totalBazar > 0) {
    final rem = <String, int>{};
    var assigned = 0;
    for (final u in participants) {
      final n = meals[u]! * totalBazar;
      cost[u] = n ~/ totalMeals;
      rem[u] = n % totalMeals;
      assigned += cost[u]!;
    }
    var left = totalBazar - assigned;
    final order = [...participants]
      ..sort((a, b) {
        final c = rem[b]!.compareTo(rem[a]!);
        return c != 0
            ? c
            : participants.indexOf(a).compareTo(participants.indexOf(b));
      });
    for (var i = 0; left > 0 && i < order.length; i++, left--) {
      cost[order[i]] = cost[order[i]]! + 1;
    }
  }

  final uids = [
    ...participants,
    ...spent.keys.where((u) => !participants.contains(u)),
  ];
  final members = [
    for (final u in uids)
      MemberSummary(u, meals[u] ?? 0, cost[u] ?? 0, spent[u] ?? 0),
  ];

  // সর্বনিম্ন লেনদেন: বড় দেনাদারের সাথে বড় পাওনাদার
  final payers = [
    for (final m in members)
      if (m.net < 0) [m.uid, -m.net],
  ]..sort((a, b) => (b[1] as int).compareTo(a[1] as int));
  final receivers = [
    for (final m in members)
      if (m.net > 0) [m.uid, m.net],
  ]..sort((a, b) => (b[1] as int).compareTo(a[1] as int));
  final transfers = <SettleTransfer>[];
  var i = 0, j = 0;
  while (i < payers.length && j < receivers.length) {
    final pay = payers[i][1] as int;
    final get = receivers[j][1] as int;
    final x = pay < get ? pay : get;
    transfers.add(
      SettleTransfer(payers[i][0] as String, receivers[j][0] as String, x),
    );
    payers[i][1] = pay - x;
    receivers[j][1] = get - x;
    if (payers[i][1] == 0) i++;
    if (receivers[j][1] == 0) j++;
  }

  return MonthSummary(
    totalMeals: totalMeals,
    totalBazarPaisa: totalBazar,
    members: members,
    transfers: transfers,
  );
}
