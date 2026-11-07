import '../../core/dates/date_utils.dart';
import '../../features/summary/month_calculator.dart' show BazarLine;

class BazarEntry {
  final String id;
  final String date; // "yyyy-MM-dd"
  final String buyerUid;
  final int amountPaisa;
  final String items;
  final bool deleted; // soft delete
  final String createdBy;
  final DateTime? createdAt;
  final String? updatedBy;
  final DateTime? updatedAt;
  final String? lastHistoryId;

  const BazarEntry({
    required this.id,
    required this.date,
    required this.buyerUid,
    required this.amountPaisa,
    this.items = '',
    this.deleted = false,
    required this.createdBy,
    this.createdAt,
    this.updatedBy,
    this.updatedAt,
    this.lastHistoryId,
  });

  BazarEntry copyWith({
    String? date,
    String? buyerUid,
    int? amountPaisa,
    String? items,
    bool? deleted,
    String? updatedBy,
    DateTime? updatedAt,
    String? lastHistoryId,
  }) => BazarEntry(
    id: id,
    date: date ?? this.date,
    buyerUid: buyerUid ?? this.buyerUid,
    amountPaisa: amountPaisa ?? this.amountPaisa,
    items: items ?? this.items,
    deleted: deleted ?? this.deleted,
    createdBy: createdBy,
    createdAt: createdAt,
    updatedBy: updatedBy ?? this.updatedBy,
    updatedAt: updatedAt ?? this.updatedAt,
    lastHistoryId: lastHistoryId ?? this.lastHistoryId,
  );

  BazarLine toLine() =>
      BazarLine(buyerUid: buyerUid, amountPaisa: amountPaisa, deleted: deleted);

  /// createdAt/updatedAt: Firestore লেখার সময় repository এগুলো serverTimestamp দিয়ে বদলাবে।
  Map<String, dynamic> toMap() => {
    'date': date,
    'buyerUid': buyerUid,
    'amountPaisa': amountPaisa,
    'items': items,
    'deleted': deleted,
    'createdBy': createdBy,
    if (createdAt != null) 'createdAt': createdAt,
    if (updatedBy != null) 'updatedBy': updatedBy,
    if (updatedAt != null) 'updatedAt': updatedAt,
    if (lastHistoryId != null) 'lastHistoryId': lastHistoryId,
  };

  factory BazarEntry.fromMap(String id, Map<String, dynamic> m) => BazarEntry(
    id: id,
    date: m['date'] as String,
    buyerUid: m['buyerUid'] as String,
    amountPaisa: (m['amountPaisa'] as num).toInt(),
    items: (m['items'] as String?) ?? '',
    deleted: (m['deleted'] as bool?) ?? false,
    createdBy: (m['createdBy'] as String?) ?? '',
    createdAt: DateKeys.parseTimestamp(m['createdAt']),
    updatedBy: m['updatedBy'] as String?,
    updatedAt: DateKeys.parseTimestamp(m['updatedAt']),
    lastHistoryId: m['lastHistoryId'] as String?,
  );
}
