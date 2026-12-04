import '../../data/models/duty_block.dart';
import '../../data/models/month_doc.dart';

/// ডিউটি ব্লকের সহজ রূপ। তারিখ সবসময় "yyyy-MM-dd" স্ট্রিং।
class DutyRange {
  const DutyRange(this.uid, this.from, this.to);
  final String uid;
  final String from;
  final String to;

  int get days => _utc(to).difference(_utc(from)).inDays + 1;
  DutyRange withUid(String u) => DutyRange(u, from, to);
}

DateTime _utc(String k) => DateTime.utc(
  int.parse(k.substring(0, 4)),
  int.parse(k.substring(5, 7)),
  int.parse(k.substring(8, 10)),
);
String _two(int n) => n.toString().padLeft(2, '0');
String _k(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';
String _norm(dynamic v) =>
    v is DateTime ? _k(v) : v.toString().substring(0, 10);

List<DutyRange> dutyRanges(MonthDoc m) => [
  for (final b in m.dutyBlocks)
    () {
      final map = b.toMap();
      return DutyRange(
        map['uid'] as String,
        _norm(map['from']),
        _norm(map['to']),
      );
    }(),
];

/// ঝুঁকির জায়গা: DutyBlock.fromMap-এ তারিখ স্ট্রিং হিসেবে দেওয়া হচ্ছে।
List<DutyBlock> toBlocks(List<DutyRange> ranges) => [
  for (final r in ranges)
    DutyBlock.fromMap({'uid': r.uid, 'from': r.from, 'to': r.to}),
];

String? dutyUidFor(MonthDoc m, String day) {
  for (final r in dutyRanges(m)) {
    if (day.compareTo(r.from) >= 0 && day.compareTo(r.to) <= 0) return r.uid;
  }
  return null;
}

/// D দিনকে N জনে ভাগ: প্রত্যেকে D ~/ N, প্রথম D % N জন একদিন বেশি।
/// [fromDay] দিলে তার আগের ব্লকগুলো [existing] থেকে রেখে দেওয়া হয়।
List<DutyRange> splitDuty({
  required String monthId, // yyyy-MM
  required List<String> uids,
  String? fromDay,
  List<DutyRange> existing = const [],
}) {
  final y = int.parse(monthId.substring(0, 4));
  final mo = int.parse(monthId.substring(5, 7));
  final last = DateTime.utc(y, mo + 1, 0).day;
  final start = fromDay ?? '$monthId-01';
  final startDay = int.parse(start.substring(8, 10));
  final result = <DutyRange>[];

  final prev = _k(_utc(start).subtract(const Duration(days: 1)));
  for (final r in existing) {
    if (r.from.compareTo(start) < 0) {
      result.add(
        DutyRange(r.uid, r.from, r.to.compareTo(prev) > 0 ? prev : r.to),
      );
    }
  }

  final total = last - startDay + 1;
  if (uids.isEmpty || total <= 0) return result;
  final base = total ~/ uids.length;
  final extra = total % uids.length;
  var cursor = startDay;
  for (var i = 0; i < uids.length; i++) {
        final n = base + (i >= uids.length - extra ? 1 : 0);
    if (n == 0) continue;
    result.add(
      DutyRange(
        uids[i],
        '$monthId-${_two(cursor)}',
        '$monthId-${_two(cursor + n - 1)}',
      ),
    );
    cursor += n;
  }
  return result;
}
/// [from]..[to] দিনগুলো [uid]-কে দেয়। পাশের ব্লক নিজে কেটে/জুড়ে যায়,
/// তাই ফাঁক বা ওভারল্যাপ হয় না। [uid] null হলে ওই দিনগুলো ফাঁকা হয়।
List<DutyRange> assignRange({
  required String monthId,
  required List<DutyRange> existing,
  required String from,
  required String to,
  required String? uid,
}) {
  final y = int.parse(monthId.substring(0, 4));
  final mo = int.parse(monthId.substring(5, 7));
  final last = DateTime.utc(y, mo + 1, 0).day;
  final owner = List<String?>.filled(last + 2, null);

  for (final r in existing) {
    final a = int.parse(r.from.substring(8, 10));
    final b = int.parse(r.to.substring(8, 10));
    for (var d = a; d <= b && d <= last; d++) {
      if (d >= 1) owner[d] = r.uid;
    }
  }

  final a = int.parse(from.substring(8, 10));
  final b = int.parse(to.substring(8, 10));
  final lo = a < b ? a : b;
  final hi = a < b ? b : a;
  for (var d = lo; d <= hi && d <= last; d++) {
    owner[d] = uid;
  }

  final out = <DutyRange>[];
  var d = 1;
  while (d <= last) {
    final u = owner[d];
    if (u == null) {
      d++;
      continue;
    }
    var e = d;
    while (e + 1 <= last && owner[e + 1] == u) {
      e++;
    }
    out.add(DutyRange(u, '$monthId-${_two(d)}', '$monthId-${_two(e)}'));
    d = e + 1;
  }
  return out;
}
