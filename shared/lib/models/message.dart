import '../utils/time_format.dart';

class ChatMessage {
  final String id;
  final String userId;
  final String sender;
  final String type;
  final String content;
  final DateTime createdAt;
  final String? keyCode;
  final DateTime? keyExpiresAt;
  final String? createdBy;
  final String? username;
  final String? reason;
  final String localStatus;

  const ChatMessage({
    required this.id,
    required this.userId,
    required this.sender,
    this.type = 'text',
    required this.content,
    required this.createdAt,
    this.keyCode,
    this.keyExpiresAt,
    this.createdBy,
    this.username,
    this.reason,
    this.localStatus = 'sent',
  });

  bool get isAdmin => sender.toLowerCase() == 'admin';
  bool get isUser => sender.toLowerCase() == 'user';
  bool get isKeyDelivery => type.toLowerCase() == 'key_delivery';
  bool get isKeyRequest => type.toLowerCase() == 'key_request';

  ChatMessage copyWith({String? localStatus, String? id}) => ChatMessage(
        id: id ?? this.id,
        userId: userId,
        sender: sender,
        type: type,
        content: content,
        createdAt: createdAt,
        keyCode: keyCode,
        keyExpiresAt: keyExpiresAt,
        createdBy: createdBy,
        username: username,
        reason: reason,
        localStatus: localStatus ?? this.localStatus,
      );

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final meta = json['meta'] is Map<String, dynamic>
        ? json['meta'] as Map<String, dynamic>
        : <String, dynamic>{};
    return ChatMessage(
      id: (json['id'] ?? DateTime.now().microsecondsSinceEpoch.toString()).toString(),
      userId: (json['user_id'] ?? '').toString(),
      sender: (json['sender'] ?? 'user').toString(),
      type: (json['type'] ?? json['message_type'] ?? 'text').toString(),
      content: (json['content'] ?? json['message'] ?? '').toString(),
      createdAt: parseDateTimeSafe(json['created_at'] ?? json['timestamp']) ?? DateTime.now(),
      keyCode: (json['key_code'] ?? meta['key_code'])?.toString(),
      keyExpiresAt: parseDateTimeSafe(json['expires_at'] ?? meta['expires_at']),
      createdBy: (json['created_by'] ?? meta['created_by'] ?? '@admin').toString(),
      username: (json['username'] ?? meta['username'])?.toString(),
      reason: (json['reason'] ?? meta['reason'])?.toString(),
      localStatus: 'sent',
    );
  }
}
