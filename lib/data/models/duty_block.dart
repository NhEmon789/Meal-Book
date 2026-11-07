import '../../core/dates/date_utils.dart';

class DutyBlock {
  final String uid;
  final DateTime from; // ঐ দিন সহ (UTC)
  final DateTime to; // ঐ দিন সহ (UTC)
  const DutyBlock({required this.uid, required this.from, required this.to});

  int get days => to.difference(from).inDays + 1;

  DutyBlock copyWith({String? uid, DateTime? from, DateTime? to}) => DutyBlock(
    uid: uid ?? this.uid,
    from: from ?? this.from,
    to: to ?? this.to,
  );

  /// Firestore-এ তারিখ "yyyy-MM-dd" স্ট্রিং হিসেবে থাকে (টাইমজোন সমস্যা নেই)
  Map<String, dynamic> toMap() => {
    'uid': uid,
    'from': DateKeys.dayKey(from),
    'to': DateKeys.dayKey(to),
  };

  factory DutyBlock.fromMap(Map<String, dynamic> m) => DutyBlock(
    uid: m['uid'] as String,
    from: DateKeys.parseDay(m['from'] as String),
    to: DateKeys.parseDay(m['to'] as String),
  );
}
