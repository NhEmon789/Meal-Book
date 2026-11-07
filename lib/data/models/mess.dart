import '../../core/dates/date_utils.dart';

class Mess {
  final String id;
  final String name;
  final String adminUid;
  final String inviteCode;
  final List<String> memberUids;
  final DateTime? createdAt;

  const Mess({
    required this.id,
    required this.name,
    required this.adminUid,
    required this.inviteCode,
    this.memberUids = const [],
    this.createdAt,
  });

  Mess copyWith({
    String? name,
    String? adminUid,
    String? inviteCode,
    List<String>? memberUids,
  }) => Mess(
    id: id,
    name: name ?? this.name,
    adminUid: adminUid ?? this.adminUid,
    inviteCode: inviteCode ?? this.inviteCode,
    memberUids: memberUids ?? this.memberUids,
    createdAt: createdAt,
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'adminUid': adminUid,
    'inviteCode': inviteCode,
    'memberUids': memberUids,
    if (createdAt != null) 'createdAt': createdAt,
  };

  factory Mess.fromMap(String id, Map<String, dynamic> m) => Mess(
    id: id,
    name: (m['name'] as String?) ?? '',
    adminUid: m['adminUid'] as String,
    inviteCode: (m['inviteCode'] as String?) ?? '',
    memberUids: List<String>.from((m['memberUids'] as List?) ?? const []),
    createdAt: DateKeys.parseTimestamp(m['createdAt']),
  );
}
