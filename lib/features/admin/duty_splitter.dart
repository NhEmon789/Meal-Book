import '../../data/models/duty_block.dart';
export '../../data/models/duty_block.dart';

class DutySplitter {
  const DutySplitter();

  static DateTime _d(DateTime x) => DateTime.utc(x.year, x.month, x.day);

  /// D দিন, N জন: প্রত্যেকে D ~/ N দিন, প্রথম (D % N) জন +১ দিন।
  /// উদাহরণ: ৪ জন, ৩১ দিন -> 8, 8, 8, 7
  List<DutyBlock> split({
    required List<String> uids,
    required DateTime start,
    required DateTime end,
  }) {
    if (uids.isEmpty) throw ArgumentError('কমপক্ষে একজন সদস্য লাগবে');
    final s = _d(start);
    final e = _d(end);
    final total = e.difference(s).inDays + 1;
    if (total <= 0) return [];

    final base = total ~/ uids.length;
    final extra = total % uids.length;

    final blocks = <DutyBlock>[];
    var cursor = s;
    for (var i = 0; i < uids.length; i++) {
      final len = base + (i < extra ? 1 : 0);
      if (len == 0) continue; // দিনের চেয়ে সদস্য বেশি হলে
      final to = cursor.add(Duration(days: len - 1));
      blocks.add(DutyBlock(uid: uids[i], from: cursor, to: to));
      cursor = to.add(const Duration(days: 1));
    }
    return blocks;
  }

  /// দুইজনের ব্লকের দায়িত্ব অদলবদল (তারিখ একই থাকে, uid বদলায়)।
  List<DutyBlock> swap(List<DutyBlock> blocks, int i, int j) {
    final out = [...blocks];
    final a = out[i];
    final b = out[j];
    out[i] = a.copyWith(uid: b.uid);
    out[j] = b.copyWith(uid: a.uid);
    return out;
  }

  /// [fromDate] থেকে বাকি দিনগুলো নতুন তালিকায় আবার ভাগ (মাঝমাসে কেউ এলে/গেলে)।
  /// আগের তারিখগুলো অপরিবর্তিত থাকে; [fromDate]-এর আগে শেষ হওয়া ব্লক রাখা হয়,
  /// ওই তারিখ ছুঁয়ে থাকা ব্লক ছোট করা হয়।
  List<DutyBlock> resplitFrom({
    required List<DutyBlock> existing,
    required DateTime fromDate,
    required DateTime monthEnd,
    required List<String> uids,
  }) {
    final from = _d(fromDate);
    final kept = <DutyBlock>[];
    for (final b in existing) {
      if (b.to.isBefore(from)) {
        kept.add(b);
      } else if (b.from.isBefore(from)) {
        kept.add(b.copyWith(to: from.subtract(const Duration(days: 1))));
      }
    }
    return [...kept, ...split(uids: uids, start: from, end: monthEnd)];
  }

  /// নির্দিষ্ট তারিখে কার ডিউটি (না থাকলে null)
  String? dutyOn(List<DutyBlock> blocks, DateTime date) {
    final d = _d(date);
    for (final b in blocks) {
      if (!d.isBefore(b.from) && !d.isAfter(b.to)) return b.uid;
    }
    return null;
  }
}
