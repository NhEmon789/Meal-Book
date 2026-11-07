import '../../data/models/meal_day.dart';
export '../../data/models/meal_day.dart' show MealEntry, MealDay;

/// একটি বাজার এন্ট্রি (ক্যালকুলেশনের জন্য যতটুকু লাগে)।
class BazarLine {
  final String buyerUid;
  final int amountPaisa;
  final bool deleted;
  const BazarLine({
    required this.buyerUid,
    required this.amountPaisa,
    this.deleted = false,
  });
}

class MemberResult {
  final String uid;
  final int meals;
  final int costPaisa; // মিল রেট অনুযায়ী খরচ
  final int spentPaisa; // নিজে বাজারে যা খরচ করেছেন
  const MemberResult({
    required this.uid,
    required this.meals,
    required this.costPaisa,
    required this.spentPaisa,
  });

  /// ধনাত্মক = পাবেন, ঋণাত্মক = দিতে হবে
  int get netPaisa => spentPaisa - costPaisa;
}

class Transfer {
  final String fromUid; // যিনি দেবেন
  final String toUid; // যিনি পাবেন
  final int amountPaisa;
  const Transfer(this.fromUid, this.toUid, this.amountPaisa);

  @override
  String toString() => '$fromUid -> $toUid $amountPaisa';
}

class MonthResult {
  final int totalMeals;
  final int totalBazarPaisa;
  final List<MemberResult> members;
  final List<Transfer> transfers;

  const MonthResult({
    required this.totalMeals,
    required this.totalBazarPaisa,
    required this.members,
    required this.transfers,
  });

  /// প্রদর্শনের জন্য (টাকা/মিল)। totalMeals = 0 হলে 0।
  double get mealRateTaka =>
      totalMeals == 0 ? 0 : totalBazarPaisa / totalMeals / 100;

  MemberResult? of(String uid) {
    for (final m in members) {
      if (m.uid == uid) return m;
    }
    return null;
  }
}

class MonthCalculator {
  const MonthCalculator();

  /// [participantUids] : মাসের সক্রিয় সদস্য (ক্রম বজায় থাকবে)
  /// [days]            : তারিখ -> (uid -> MealEntry)
  /// [bazar]           : মাসের সব বাজার এন্ট্রি (deleted গুলো বাদ যাবে)
  MonthResult calculate({
    required List<String> participantUids,
    required Map<String, Map<String, MealEntry>> days,
    required List<BazarLine> bazar,
  }) {
    final live = bazar.where((b) => !b.deleted).toList();

    // সদস্য তালিকা: participant আগে, তারপর বাইরের কেউ মিল/বাজারে থাকলে তারাও
    final uids = <String>[...participantUids];
    void ensure(String u) {
      if (!uids.contains(u)) uids.add(u);
    }

    for (final day in days.values) {
      day.keys.forEach(ensure);
    }
    for (final b in live) {
      ensure(b.buyerUid);
    }

    final meals = {for (final u in uids) u: 0};
    for (final day in days.values) {
      day.forEach((u, e) => meals[u] = meals[u]! + e.total);
    }
    final spent = {for (final u in uids) u: 0};
    var totalBazar = 0;
    for (final b in live) {
      spent[b.buyerUid] = spent[b.buyerUid]! + b.amountPaisa;
      totalBazar += b.amountPaisa;
    }
    final totalMeals = meals.values.fold<int>(0, (a, b) => a + b);

    final cost = _allocate(uids, meals, totalBazar, totalMeals);

    final members = [
      for (final u in uids)
        MemberResult(
          uid: u,
          meals: meals[u]!,
          costPaisa: cost[u]!,
          spentPaisa: spent[u]!,
        ),
    ];

    // মিল শূন্য হলে কারও খরচ নেই, তাই settlement তৈরি হবে না
    final transfers = totalMeals == 0 ? <Transfer>[] : settle(members);

    return MonthResult(
      totalMeals: totalMeals,
      totalBazarPaisa: totalBazar,
      members: members,
      transfers: transfers,
    );
  }

  /// Largest-remainder: শুধু integer অঙ্ক, যোগফল ঠিক totalBazar হবে।
  Map<String, int> _allocate(
    List<String> uids,
    Map<String, int> meals,
    int totalBazar,
    int totalMeals,
  ) {
    if (totalMeals == 0) return {for (final u in uids) u: 0};

    final base = <String, int>{};
    final rem = <String, int>{};
    var sum = 0;
    for (final u in uids) {
      final num = meals[u]! * totalBazar;
      base[u] = num ~/ totalMeals;
      rem[u] = num % totalMeals;
      sum += base[u]!;
    }
    var leftover = totalBazar - sum;

    // বেশি অবশিষ্টাংশ আগে; সমান হলে বেশি মিল, তারপর uid (নির্ধারিত ফল)
    final order = [...uids]
      ..sort((a, b) {
        final r = rem[b]!.compareTo(rem[a]!);
        if (r != 0) return r;
        final m = meals[b]!.compareTo(meals[a]!);
        if (m != 0) return m;
        return a.compareTo(b);
      });
    for (final u in order) {
      if (leftover == 0) break;
      base[u] = base[u]! + 1;
      leftover--;
    }
    return base;
  }

  /// সর্বনিম্ন লেনদেন তালিকা: সবচেয়ে বড় দেনাদার -> সবচেয়ে বড় পাওনাদার (greedy)।
  List<Transfer> settle(List<MemberResult> members) {
    final payers = <_Bal>[]; // দিতে হবে
    final receivers = <_Bal>[]; // পাবেন
    for (final m in members) {
      if (m.netPaisa < 0) payers.add(_Bal(m.uid, -m.netPaisa));
      if (m.netPaisa > 0) receivers.add(_Bal(m.uid, m.netPaisa));
    }
    int cmp(_Bal a, _Bal b) {
      final c = b.amount.compareTo(a.amount);
      return c != 0 ? c : a.uid.compareTo(b.uid);
    }

    final result = <Transfer>[];
    while (payers.isNotEmpty && receivers.isNotEmpty) {
      payers.sort(cmp);
      receivers.sort(cmp);
      final p = payers.first;
      final r = receivers.first;
      final amt = p.amount < r.amount ? p.amount : r.amount;
      result.add(Transfer(p.uid, r.uid, amt));
      p.amount -= amt;
      r.amount -= amt;
      if (p.amount == 0) payers.removeAt(0);
      if (r.amount == 0) receivers.removeAt(0);
    }
    return result;
  }
}

class _Bal {
  final String uid;
  int amount;
  _Bal(this.uid, this.amount);
}
