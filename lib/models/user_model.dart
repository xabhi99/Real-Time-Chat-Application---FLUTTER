class ChatUser {
  final String uid;
  final String name;
  final String email;
  final DateTime? createdAt;

  ChatUser({
    required this.uid,
    required this.name,
    required this.email,
    this.createdAt,
  });

  factory ChatUser.fromMap(String uid, Map<String, dynamic> data) {
    return ChatUser(
      uid: uid,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      createdAt: data['createdAt']?.toDate(),
    );
  }

  bool? get isOnline => null;

  get lastSeen => null;
}
