class ChatUser {
  ChatUser({
    required this.id,
    required this.username,
    required this.email,
    required this.phone,
    required this.image,
    required this.about,
    required this.isOnline,
    required this.lastActive,
    required this.createdAt,
    required this.pushToken,
  });

  late final String id;
  late final String username;
  late final String email;
  late final String phone;
  late final String image;
  late final String about;
  late final bool isOnline;
  late final String lastActive;
  late final String createdAt;
  late final String pushToken;

  /// 🔽 Firestore → App
  ChatUser.fromJson(Map<String, dynamic> json) {
    id = json['id'] ?? '';
    username = json['username'] ?? '';
    email = json['email'] ?? '';
    phone = json['phone'] ?? '';
    image = json['image'] ?? '';
    about = json['about'] ?? '';
    isOnline = json['is_online'] ?? false;
    lastActive = json['last_active']?.toString() ?? '';
    createdAt = json['created_at']?.toString() ?? '';
    pushToken = json['push_token'] ?? '';
  }

  /// 🔼 App → Firestore
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'phone': phone,
      'image': image,
      'about': about,
      'is_online': isOnline,
      'last_active': lastActive,
      'created_at': createdAt,
      'push_token': pushToken,
    };
  }
}
