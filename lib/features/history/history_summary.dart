import '../../data/models/history_entry.dart';

/// চিপের লেখা বানাতে যা যা লাগে (বাংলা শব্দ ও ফরম্যাটার)।
/// UI এখানে AppL10n ও ফরম্যাটার ঢুকিয়ে দেয়, তাই এই ফাইলে Flutter লাগে না।
class SummaryText {
  const SummaryText({
    required this.lunch,
    required this.dinner,
    required this.guestLunch,
    required this.guestDinner,
    required this.members,
    required this.settled,
    required this.running,
    required this.resplit,
    required this.admin,
    required this.name,
    required this.digits,
    required this.money,
    required this.day,
  });

  final String lunch;
  final String dinner;
  final String guestLunch;
  final String guestDinner;
  final String members; // "সদস্য"
  final String settled; // "মাস সেটল হয়েছে"
  final String running; // "মাস চলছে"
  final String resplit; // "ডিউটি আবার ভাগ হয়েছে"
  final String admin; // "অ্যাডমিন"
  final String Function(String uid) name;
  final String Function(String digits) digits; // '3' -> '৩'
  final String Function(int paisa) money;
  final String Function(String dayKey) day; // "2026-10-12" -> "১২ অক্টো"
}

/// একটি history এন্ট্রির মূল পরিবর্তনগুলো ছোট লেখার তালিকায়।
/// অচেনা বা ভাঙা ডেটায় কখনো exception ছোড়ে না, খালি তালিকা দেয়।
List<String> summarizeHistory(HistoryEntry e, SummaryText s) {
  try {
    return switch (e.entity) {
      HistoryEntity.meal => _meal(e, s),
      HistoryEntity.bazar => _bazar(e, s),
      HistoryEntity.duty => _duty(e, s),
      HistoryEntity.month => _month(e, s),
      HistoryEntity.member => _member(e, s),
    };
  } catch (_) {
    return const [];
  }
}

Map<String, dynamic> _asMap(Object? v) =>
    v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

int _asInt(Object? v) => v is num ? v.toInt() : 0;

// ---------- মিল ----------
List<String> _meal(HistoryEntry e, SummaryText s) {
  final uids = e.after.keys.toList()
    ..sort((a, b) => s.name(a).compareTo(s.name(b)));
  final fields = <(String, String)>[
    ('l', s.lunch),
    ('d', s.dinner),
    ('lg', s.guestLunch),
    ('dg', s.guestDinner),
  ];
  final out = <String>[];
  for (final uid in uids) {
    final b = _asMap(e.before[uid]);
    final a = _asMap(e.after[uid]);
    for (final (key, label) in fields) {
      final bv = _asInt(b[key]);
      final av = _asInt(a[key]);
      if (bv != av) {
        out.add(
          '${s.name(uid)} · $label ${s.digits('$bv')} → ${s.digits('$av')}',
        );
      }
    }
  }
  return out;
}

// ---------- বাজার ----------
List<String> _bazar(HistoryEntry e, SummaryText s) {
  final a = e.after;
  final b = e.before;

  final isUpdate =
      e.action == HistoryAction.update && a.isNotEmpty && b.isNotEmpty;
  if (isUpdate) {
    final out = <String>[];
    final bAmount = b['amountPaisa'];
    final aAmount = a['amountPaisa'];
    if (bAmount is int && aAmount is int && bAmount != aAmount) {
      out.add('${s.money(bAmount)} → ${s.money(aAmount)}');
    }
    final bBuyer = b['buyerUid'];
    final aBuyer = a['buyerUid'];
    if (bBuyer is String && aBuyer is String && bBuyer != aBuyer) {
      out.add('${s.name(bBuyer)} → ${s.name(aBuyer)}');
    }
    final bDate = b['date'];
    final aDate = a['date'];
    if (bDate is String && aDate is String && bDate != aDate) {
      out.add('${s.day(bDate)} → ${s.day(aDate)}');
    }
    final bItems = (b['items'] ?? '').toString();
    final aItems = (a['items'] ?? '').toString();
    if (bItems != aItems && aItems.isNotEmpty) out.add(aItems);
    if (out.isNotEmpty) return out;
  }

  // যোগ / মোছা / ফেরানো: "তারিখ · টাকা"
  final src = a.isNotEmpty ? a : b;
  final date = src['date'];
  final amount = src['amountPaisa'];
  final parts = <String>[
    if (date is String) s.day(date),
    if (amount is int) s.money(amount),
  ];
  return parts.isEmpty ? const [] : [parts.join(' · ')];
}

// ---------- ডিউটি ----------
class _Block {
  const _Block(this.uid, this.from, this.to);
  final String uid;
  final String from;
  final String to;
}

List<_Block> _blocks(Object? v) => v is List
    ? [
        for (final x in v)
          if (x is Map) _Block('${x['uid']}', '${x['from']}', '${x['to']}'),
      ]
    : const <_Block>[];

List<String> _duty(HistoryEntry e, SummaryText s) {
  final b = _blocks(e.before['dutyBlocks']);
  final a = _blocks(e.after['dutyBlocks']);
  if (b.isEmpty && a.isEmpty) return const [];
  if (b.isEmpty || b.length != a.length) return [s.resplit];

  final diff = <int>[];
  for (var i = 0; i < a.length; i++) {
    if (b[i].from != a[i].from || b[i].to != a[i].to) return [s.resplit];
    if (b[i].uid != a[i].uid) diff.add(i);
  }
  if (diff.isEmpty) return const [];

  if (diff.length == 2) {
    final i = diff[0];
    final j = diff[1];
    if (b[i].uid == a[j].uid && b[j].uid == a[i].uid) {
      return ['${s.name(b[i].uid)} ↔ ${s.name(b[j].uid)}'];
    }
  }
  if (diff.length == 1) {
    final i = diff[0];
    return ['${s.name(b[i].uid)} → ${s.name(a[i].uid)}'];
  }
  return [s.resplit];
}

// ---------- মাস ----------
List<String> _month(HistoryEntry e, SummaryText s) {
  final b = e.before;
  final a = e.after;

  final sb = b['status'];
  final sa = a['status'];
  if (sa is String && sb is String && sa != sb) {
    return [sa == 'settled' ? s.settled : s.running];
  }

  final pb = b['participantUids'];
  final pa = a['participantUids'];
  if (pb is List && pa is List && pb.length != pa.length) {
    return [
      '${s.members} ${s.digits('${pb.length}')} → ${s.digits('${pa.length}')}',
    ];
  }

  final from = a['startDate'];
  final to = a['endDate'];
  if (b.isEmpty && from is String && to is String) {
    return ['${s.day(from)} – ${s.day(to)}'];
  }
  return const [];
}

// ---------- সদস্য ----------
List<String> _member(HistoryEntry e, SummaryText s) {
  final a = e.after;
  final b = e.before;

  final admin = a['adminUid'];
  if (admin is String) return ['${s.admin} · ${s.name(admin)}'];

  if (b['isActive'] == true && a['isActive'] == false) {
    return [s.name(e.entityId)];
  }
  final n = a['name'];
  if (n is String && n.isNotEmpty) return [n];
  return const [];
}
