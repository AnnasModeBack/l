import '../utils/time_format.dart';

class AppUser {
  final String userId;
  final String username;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final int unreadCount;

  const AppUser({
    required this.userId,
    required this.username,
    this.lastMessage,
    this.lastMessageAt,
    this.unreadCount = 0,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      userId: (json['user_id'] ?? json['id'] ?? '').toString(),
      username: (json['username'] ?? json['name'] ?? 'User').toString(),
      lastMessage: json['last_message']?.toString(),
      lastMessageAt: parseDateTimeSafe(json['last_message_at'] ?? json['updated_at']),
      unreadCount: int.tryParse((json['unread_count'] ?? json['unread'] ?? 0).toString()) ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'username': username,
        'last_message': lastMessage,
        'last_message_at': lastMessageAt?.toIso8601String(),
        'unread_count': unreadCount,
      };
}
