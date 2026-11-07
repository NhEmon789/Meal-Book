import '../../core/dates/date_utils.dart';
import 'duty_block.dart';

enum MonthStatus { open, settled }

class MonthDoc {
  final String id; // "yyyy-MM"
  final MonthStatus status;
  final DateTime startDate; // UTC
  final DateTime endDate; // UTC
  final List<String> participantUids;
  final List<DutyBlock> dutyBlocks;
  final Map<String, int>
  extraCharges; // সংরক্ষিত (ভবিষ্যতে খালা চার্জ: uid -> পয়সা)
  final String? lastHistoryId;

  const MonthDoc({
    required this.id,
    this.status = MonthStatus.open,
    required this.startDate,
    required this.endDate,
    this.participantUids = const [],
    this.dutyBlocks = const [],
    this.extraCharges = const {},
    this.lastHistoryId,
  });

  bool get isOpen => status == MonthStatus.open;

  MonthDoc copyWith({
    MonthStatus? status,
    List<String>? participantUids,
    List<DutyBlock>? dutyBlocks,
    Map<String, int>? extraCharges,
    String? lastHistoryId,
  }) => MonthDoc(
    id: id,
    status: status ?? this.status,
    startDate: startDate,
    endDate: endDate,
    participantUids: participantUids ?? this.participantUids,
    dutyBlocks: dutyBlocks ?? this.dutyBlocks,
    extraCharges: extraCharges ?? this.extraCharges,
    lastHistoryId: lastHistoryId ?? this.lastHistoryId,
  );

  Map<String, dynamic> toMap() => {
    'status': status.name,
    'startDate': DateKeys.dayKey(startDate),
    'endDate': DateKeys.dayKey(endDate),
    'participantUids': participantUids,
    'dutyBlocks': dutyBlocks.map((b) => b.toMap()).toList(),
    'extraCharges': extraCharges,
    if (lastHistoryId != null) 'lastHistoryId': lastHistoryId,
  };

  factory MonthDoc.fromMap(String id, Map<String, dynamic> m) => MonthDoc(
    id: id,
    status: MonthStatus.values.byName((m['status'] as String?) ?? 'open'),
    startDate: DateKeys.parseDay(m['startDate'] as String),
    endDate: DateKeys.parseDay(m['endDate'] as String),
    participantUids: List<String>.from(
      (m['participantUids'] as List?) ?? const [],
    ),
    dutyBlocks: [
      for (final b in (m['dutyBlocks'] as List?) ?? const [])
        DutyBlock.fromMap(Map<String, dynamic>.from(b as Map)),
    ],
    extraCharges: {
      for (final e in ((m['extraCharges'] as Map?) ?? const {}).entries)
        e.key as String: (e.value as num).toInt(),
    },
    lastHistoryId: m['lastHistoryId'] as String?,
  );
}
