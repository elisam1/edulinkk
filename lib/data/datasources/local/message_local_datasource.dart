import 'package:hive_flutter/hive_flutter.dart';
import '../../models/message_model.dart';

/// Local datasource for messages using Hive
class MessageLocalDatasource {
  static const String _boxName = 'messages';
  static const String _pendingSyncBoxName = 'messages_pending_sync';

  Box<Map>? _messagesBox;
  Box<Map>? _pendingSyncBox;

  Future<void> init() async {
    _messagesBox = await Hive.openBox<Map>(_boxName);
    _pendingSyncBox = await Hive.openBox<Map>(_pendingSyncBoxName);
  }

  Box<Map> get _messages {
    if (_messagesBox == null || !_messagesBox!.isOpen) {
      throw Exception('Messages box not initialized. Call init() first.');
    }
    return _messagesBox!;
  }

  Box<Map> get _pendingSync {
    if (_pendingSyncBox == null || !_pendingSyncBox!.isOpen) {
      throw Exception('Pending sync box not initialized. Call init() first.');
    }
    return _pendingSyncBox!;
  }

  /// Get all cached messages
  Future<List<MessageModel>> getAllMessages() async {
    final messages = _messages.values.map((data) {
      return MessageModel.fromJson(Map<String, dynamic>.from(data));
    }).toList();
    return messages..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// Get messages for a user (sent or received)
  Future<List<MessageModel>> getUserMessages(String userId) async {
    final allMessages = await getAllMessages();
    return allMessages
        .where((m) => m.senderId == userId || m.recipientId == userId)
        .toList();
  }

  /// Get conversation between two users
  Future<List<MessageModel>> getConversation(
      String userId, String otherUserId) async {
    final allMessages = await getAllMessages();
    return allMessages
        .where((m) =>
            (m.senderId == userId && m.recipientId == otherUserId) ||
            (m.senderId == otherUserId && m.recipientId == userId))
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  /// Get unread messages count for a user
  Future<int> getUnreadCount(String userId) async {
    final allMessages = await getAllMessages();
    return allMessages
        .where((m) => m.recipientId == userId && !m.isRead)
        .length;
  }

  /// Get conversations list (grouped by other participant)
  Future<List<ConversationModel>> getConversations(String userId) async {
    final messages = await getUserMessages(userId);

    // Group messages by conversation participant
    final Map<String, List<MessageModel>> conversationMap = {};
    for (final message in messages) {
      final otherUserId = message.getOtherParticipantId(userId);
      conversationMap.putIfAbsent(otherUserId, () => []).add(message);
    }

    // Create conversation models
    final conversations = <ConversationModel>[];
    for (final entry in conversationMap.entries) {
      final otherUserId = entry.key;
      final msgs = entry.value
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final lastMessage = msgs.first;
      final unreadCount =
          msgs.where((m) => m.recipientId == userId && !m.isRead).length;

      conversations.add(ConversationModel(
        id: '${userId}_$otherUserId',
        otherUserId: otherUserId,
        otherUserName: lastMessage.getOtherParticipantName(userId) ?? 'Unknown',
        otherUserRole: lastMessage.senderId == userId
            ? lastMessage.recipientRole
            : lastMessage.senderRole,
        otherUserAvatar:
            lastMessage.senderId == userId ? null : lastMessage.senderAvatarUrl,
        lastMessage: lastMessage,
        unreadCount: unreadCount,
      ));
    }

    // Sort by last message time
    conversations.sort((a, b) {
      final aTime =
          a.lastMessage?.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bTime =
          b.lastMessage?.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bTime.compareTo(aTime);
    });

    return conversations;
  }

  /// Get a specific message
  Future<MessageModel?> getMessage(String id) async {
    final data = _messages.get(id);
    if (data == null) return null;
    return MessageModel.fromJson(Map<String, dynamic>.from(data));
  }

  /// Save a message
  Future<void> saveMessage(MessageModel message) async {
    await _messages.put(message.id, message.toJson());
  }

  /// Save multiple messages
  Future<void> saveMessages(List<MessageModel> messages) async {
    final entries = {for (var msg in messages) msg.id: msg.toJson()};
    await _messages.putAll(entries);
  }

  /// Delete a message
  Future<void> deleteMessage(String id) async {
    await _messages.delete(id);
    await _pendingSync.delete(id);
  }

  /// Clear all messages
  Future<void> clearAllMessages() async {
    await _messages.clear();
    await _pendingSync.clear();
  }

  /// Mark message as read
  Future<void> markAsRead(String id) async {
    final message = await getMessage(id);
    if (message != null) {
      final updated = message.copyWith(
        isRead: true,
        readAt: DateTime.now(),
      );
      await saveMessage(updated);
    }
  }

  /// Mark all messages in a conversation as read
  Future<void> markConversationAsRead(String userId, String senderId) async {
    final allMessages = await getAllMessages();
    final conversationMessages = allMessages
        .where((m) =>
            (m.senderId == senderId && m.recipientId == userId) ||
            (m.senderId == userId && m.recipientId == senderId))
        .toList();

    for (final message in conversationMessages) {
      if (message.recipientId == userId && !message.isRead) {
        final updated = message.copyWith(
          isRead: true,
          readAt: DateTime.now(),
        );
        await saveMessage(updated);
      }
    }
  }

  /// Add message to pending sync queue
  Future<void> addToPendingSync(MessageModel message) async {
    final updated = message.copyWith(isPendingSync: true, isSynced: false);
    await saveMessage(updated);
    await _pendingSync.put(message.id, updated.toJson());
  }

  /// Get all pending sync messages
  Future<List<MessageModel>> getPendingSyncMessages() async {
    final messages = _pendingSync.values.map((data) {
      return MessageModel.fromJson(Map<String, dynamic>.from(data));
    }).toList();
    return messages;
  }

  /// Mark message as synced
  Future<void> markAsSynced(String id) async {
    final message = await getMessage(id);
    if (message != null) {
      final updated = message.copyWith(
        isSynced: true,
        isPendingSync: false,
      );
      await saveMessage(updated);
      await _pendingSync.delete(id);
    }
  }

  /// Search messages
  Future<List<MessageModel>> searchMessages(String userId, String query) async {
    final messages = await getUserMessages(userId);
    final lowerQuery = query.toLowerCase();
    return messages
        .where((m) =>
            m.content.toLowerCase().contains(lowerQuery) ||
            (m.subject?.toLowerCase().contains(lowerQuery) ?? false) ||
            (m.senderName?.toLowerCase().contains(lowerQuery) ?? false))
        .toList();
  }

  /// Get last sync time
  Future<DateTime?> getLastSyncTime() async {
    final syncBox = await Hive.openBox('sync_metadata');
    final timestamp = syncBox.get('messages_last_sync');
    if (timestamp != null) {
      return DateTime.parse(timestamp as String);
    }
    return null;
  }

  /// Set last sync time
  Future<void> setLastSyncTime(DateTime time) async {
    final syncBox = await Hive.openBox('sync_metadata');
    await syncBox.put('messages_last_sync', time.toIso8601String());
  }
}
