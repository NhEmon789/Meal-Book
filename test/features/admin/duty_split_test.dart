import 'package:flutter_test/flutter_test.dart';
import 'package:mealmanagement/features/admin/duty_splitter.dart';

void main() {
  const s = DutySplitter();
  final uids4 = ['a', 'b', 'c', 'd'];

  test('৪ জন, ৩১ দিন -> 8, 8, 8, 7', () {
    final b = s.split(
      uids: uids4,
      start: DateTime.utc(2026, 10, 1),
      end: DateTime.utc(2026, 10, 31),
    );
    expect(b.map((x) => x.days).toList(), [8, 8, 8, 7]);
    expect(b.first.from, DateTime.utc(2026, 10, 1));
    expect(b.last.to, DateTime.utc(2026, 10, 31));
  });

  test('৪ জন, ৩০ দিন -> 8, 8, 7, 7', () {
    final b = s.split(
      uids: uids4,
      start: DateTime.utc(2026, 11, 1),
      end: DateTime.utc(2026, 11, 30),
    );
    expect(b.map((x) => x.days).toList(), [8, 8, 7, 7]);
  });

  test('ব্লকগুলো ফাঁক বা ওভারল্যাপ ছাড়া পরপর', () {
    final b = s.split(
      uids: ['a', 'b', 'c'],
      start: DateTime.utc(2026, 10, 1),
      end: DateTime.utc(2026, 10, 31),
    );
    for (var i = 1; i < b.length; i++) {
      expect(b[i].from.difference(b[i - 1].to).inDays, 1);
    }
  });

  test('swap: uid বদলায়, তারিখ নয়', () {
    final b = s.split(
      uids: uids4,
      start: DateTime.utc(2026, 10, 1),
      end: DateTime.utc(2026, 10, 31),
    );
    final w = s.swap(b, 0, 3);
    expect(w[0].uid, 'd');
    expect(w[3].uid, 'a');
    expect(w[0].from, b[0].from);
    expect(w[0].days, b[0].days);
  });

  test('resplitFrom: মাঝমাসে নতুন সদস্য এলে বাকি দিন আবার ভাগ', () {
    final b = s.split(
      uids: uids4,
      start: DateTime.utc(2026, 10, 1),
      end: DateTime.utc(2026, 10, 31),
    );
    final r = s.resplitFrom(
      existing: b,
      fromDate: DateTime.utc(2026, 10, 12),
      monthEnd: DateTime.utc(2026, 10, 31),
      uids: ['a', 'b', 'c', 'd', 'e'],
    );
    // ১১ তারিখ পর্যন্ত আগের ডিউটি অপরিবর্তিত
    expect(
      s.dutyOn(r, DateTime.utc(2026, 10, 11)),
      s.dutyOn(b, DateTime.utc(2026, 10, 11)),
    );
    // ১২–৩১ = ২০ দিন, ৫ জনে ৪ করে
    final tail = r.where((x) => !x.from.isBefore(DateTime.utc(2026, 10, 12)));
    expect(tail.map((x) => x.days).toList(), [4, 4, 4, 4, 4]);
    // পুরো মাস ঢাকা, কোনো দিন বাদ নেই
    for (var d = 1; d <= 31; d++) {
      expect(s.dutyOn(r, DateTime.utc(2026, 10, d)), isNotNull);
    }
  });
}
