import 'package:equatable/equatable.dart';

/// Message model for parent-teacher communication
class MessageModel extends Equatable {
  final String id;
  final String senderId;
  final String recipientId;
  final String? subject;
  final String content;
  final bool isRead;
  final DateTime? readAt;
  final DateTime createdAt;

  // Joined data (from related tables)
  final String? senderName;
  final String? senderRole;
  final String? senderAvatarUrl;
  final String? recipientName;
  final String? recipientRole;

  // For offline sync
  final bool isSynced;
  final bool isPendingSync;

  const MessageModel({
    required this.id,
    required this.senderId,
    required this.recipientId,
    this.subject,
    required this.content,
    this.isRead = false,
    this.readAt,
    required this.createdAt,
    this.senderName,
    this.senderRole,
    this.senderAvatarUrl,
    this.recipientName,
    this.recipientRole,
    this.isSynced = true,
    this.isPendingSync = false,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    // Handle nested sender/recipient data if present
    final sender = json['sender'] as Map<String, dynamic>?;
    final recipient = json['recipient'] as Map<String, dynamic>?;

    return MessageModel(
      id: json['id'] as String,
      senderId: json['sender_id'] as String,
      recipientId: json['recipient_id'] as String,
      subject: json['subject'] as String?,
      content: json['content'] as String,
      isRead: json['is_read'] as bool? ?? false,
      readAt: json['read_at'] != null
          ? DateTime.parse(json['read_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      senderName:
          sender?['full_name'] as String? ?? json['sender_name'] as String?,
      senderRole: sender?['role'] as String? ?? json['sender_role'] as String?,
      senderAvatarUrl: sender?['avatar_url'] as String? ??
          json['sender_avatar_url'] as String?,
      recipientName: recipient?['full_name'] as String? ??
          json['recipient_name'] as String?,
      recipientRole:
          recipient?['role'] as String? ?? json['recipient_role'] as String?,
      isSynced: json['is_synced'] as bool? ?? true,
      isPendingSync: json['is_pending_sync'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender_id': senderId,
      'recipient_id': recipientId,
      'subject': subject,
      'content': content,
      'is_read': isRead,
      'read_at': readAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'sender_name': senderName,
      'sender_role': senderRole,
      'sender_avatar_url': senderAvatarUrl,
      'recipient_name': recipientName,
      'recipient_role': recipientRole,
      'is_synced': isSynced,
      'is_pending_sync': isPendingSync,
    };
  }

  /// Convert to JSON for Supabase (excludes local-only and joined fields)
  Map<String, dynamic> toSupabaseJson() {
    return {
      'id': id,
      'sender_id': senderId,
      'recipient_id': recipientId,
      'subject': subject,
      'content': content,
      'is_read': isRead,
      'read_at': readAt?.toIso8601String(),
    };
  }

  MessageModel copyWith({
    String? id,
    String? senderId,
    String? recipientId,
    String? subject,
    String? content,
    bool? isRead,
    DateTime? readAt,
    DateTime? createdAt,
    String? senderName,
    String? senderRole,
    String? senderAvatarUrl,
    String? recipientName,
    String? recipientRole,
    bool? isSynced,
    bool? isPendingSync,
  }) {
    return MessageModel(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      recipientId: recipientId ?? this.recipientId,
      subject: subject ?? this.subject,
      content: content ?? this.content,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt ?? this.createdAt,
      senderName: senderName ?? this.senderName,
      senderRole: senderRole ?? this.senderRole,
      senderAvatarUrl: senderAvatarUrl ?? this.senderAvatarUrl,
      recipientName: recipientName ?? this.recipientName,
      recipientRole: recipientRole ?? this.recipientRole,
      isSynced: isSynced ?? this.isSynced,
      isPendingSync: isPendingSync ?? this.isPendingSync,
    );
  }

  /// Check if this message is from a given user
  bool isFromUser(String userId) => senderId == userId;

  /// Check if this message is to a given user
  bool isToUser(String userId) => recipientId == userId;

  /// Get the other participant's ID (for conversation view)
  String getOtherParticipantId(String currentUserId) {
    return senderId == currentUserId ? recipientId : senderId;
  }

  /// Get the other participant's name
  String? getOtherParticipantName(String currentUserId) {
    return senderId == currentUserId ? recipientName : senderName;
  }

  @override
  List<Object?> get props => [
        id,
        senderId,
        recipientId,
        subject,
        content,
        isRead,
        readAt,
        createdAt,
        senderName,
        senderRole,
        senderAvatarUrl,
        recipientName,
        recipientRole,
        isSynced,
        isPendingSync,
      ];
}

/// Conversation thread model (groups messages by participants)
class ConversationModel extends Equatable {
  final String id; // Unique conversation ID
  final String otherUserId; // ID of the other participant
  final String otherUserName;
  final String? otherUserRole;
  final String? otherUserAvatar;
  final MessageModel? lastMessage;
  final int unreadCount;

  const ConversationModel({
    required this.id,
    required this.otherUserId,
    required this.otherUserName,
    this.otherUserRole,
    this.otherUserAvatar,
    this.lastMessage,
    this.unreadCount = 0,
  });

  // For backwards compatibility
  String get participantName => otherUserName;
  String? get participantRole => otherUserRole;
  String? get participantAvatarUrl => otherUserAvatar;

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      id: json['id'] as String,
      otherUserId: json['other_user_id'] as String,
      otherUserName: json['other_user_name'] as String,
      otherUserRole: json['other_user_role'] as String?,
      otherUserAvatar: json['other_user_avatar'] as String?,
      lastMessage: json['last_message'] != null
          ? MessageModel.fromJson(json['last_message'] as Map<String, dynamic>)
          : null,
      unreadCount: json['unread_count'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'other_user_id': otherUserId,
      'other_user_name': otherUserName,
      'other_user_role': otherUserRole,
      'other_user_avatar': otherUserAvatar,
      'last_message': lastMessage?.toJson(),
      'unread_count': unreadCount,
    };
  }

  ConversationModel copyWith({
    String? id,
    String? otherUserId,
    String? otherUserName,
    String? otherUserRole,
    String? otherUserAvatar,
    MessageModel? lastMessage,
    int? unreadCount,
  }) {
    return ConversationModel(
      id: id ?? this.id,
      otherUserId: otherUserId ?? this.otherUserId,
      otherUserName: otherUserName ?? this.otherUserName,
      otherUserRole: otherUserRole ?? this.otherUserRole,
      otherUserAvatar: otherUserAvatar ?? this.otherUserAvatar,
      lastMessage: lastMessage ?? this.lastMessage,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }

  @override
  List<Object?> get props => [
        id,
        otherUserId,
        otherUserName,
        otherUserRole,
        otherUserAvatar,
        lastMessage,
        unreadCount,
      ];
}
