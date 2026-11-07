class AppUser {
  final String uid;
  final String displayName;
  final String email;
  final String? photoUrl;
  final String? messId;

  const AppUser({
    required this.uid,
    required this.displayName,
    required this.email,
    this.photoUrl,
    this.messId,
  });

  Map<String, dynamic> toMap() => {
    'displayName': displayName,
    'email': email,
    'photoUrl': photoUrl,
    'messId': messId,
  };

  factory AppUser.fromMap(String uid, Map<String, dynamic> m) => AppUser(
    uid: uid,
    displayName: (m['displayName'] as String?) ?? '',
    email: (m['email'] as String?) ?? '',
    photoUrl: m['photoUrl'] as String?,
    messId: m['messId'] as String?,
  );
}
