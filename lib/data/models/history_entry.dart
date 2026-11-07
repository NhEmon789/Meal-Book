import '../../core/dates/date_utils.dart';

enum HistoryAction { create, update, delete, restore }

enum HistoryEntity { meal, bazar, duty, month, member }

class HistoryEntry {
  final String id;
  final DateTime? ts;
  final String actorUid;
  final String actorName;
  final HistoryAction action;
  final HistoryEntity entity;
  final String entityId;
  final String monthId;
  final Map<String, dynamic> before;
  final Map<String, dynamic> after;

  const HistoryEntry({
    required this.id,
    this.ts,
    required this.actorUid,
    required this.actorName,
    required this.action,
    required this.entity,
    required this.entityId,
    required this.monthId,
    this.before = const {},
    this.after = const {},
  });

  /// ts: Firestore লেখার সময় repository serverTimestamp দিয়ে বদলাবে।
  Map<String, dynamic> toMap() => {
    if (ts != null) 'ts': ts,
    'actorUid': actorUid,
    'actorName': actorName,
    'action': action.name,
    'entity': entity.name,
    'entityId': entityId,
    'monthId': monthId,
    'before': before,
    'after': after,
  };

  factory HistoryEntry.fromMap(String id, Map<String, dynamic> m) =>
      HistoryEntry(
        id: id,
        ts: DateKeys.parseTimestamp(m['ts']),
        actorUid: m['actorUid'] as String,
        actorName: (m['actorName'] as String?) ?? '',
        action: HistoryAction.values.byName(m['action'] as String),
        entity: HistoryEntity.values.byName(m['entity'] as String),
        entityId: (m['entityId'] as String?) ?? '',
        monthId: (m['monthId'] as String?) ?? '',
        before: Map<String, dynamic>.from((m['before'] as Map?) ?? const {}),
        after: Map<String, dynamic>.from((m['after'] as Map?) ?? const {}),
      );
}
