import '../../core/dates/date_utils.dart';

class Member {
  final String uid;
  final String name;
  final String? photoUrl;
  final DateTime? joinedAt;
  final bool isActive;

  const Member({
    required this.uid,
    required this.name,
    this.photoUrl,
    this.joinedAt,
    this.isActive = true,
  });

  Member copyWith({String? name, String? photoUrl, bool? isActive}) => Member(
    uid: uid,
    name: name ?? this.name,
    photoUrl: photoUrl ?? this.photoUrl,
    joinedAt: joinedAt,
    isActive: isActive ?? this.isActive,
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'photoUrl': photoUrl,
    if (joinedAt != null) 'joinedAt': joinedAt,
    'isActive': isActive,
  };

  factory Member.fromMap(String uid, Map<String, dynamic> m) => Member(
    uid: uid,
    name: (m['name'] as String?) ?? '',
    photoUrl: m['photoUrl'] as String?,
    joinedAt: DateKeys.parseTimestamp(m['joinedAt']),
    isActive: (m['isActive'] as bool?) ?? true,
  );
}
