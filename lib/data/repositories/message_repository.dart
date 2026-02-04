import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../datasources/local/message_local_datasource.dart';
import '../datasources/remote/message_remote_datasource.dart';
import '../models/message_model.dart';
import '../../core/services/connectivity_service.dart';

/// Repository for messages with offline-first support
class MessageRepository {
  final MessageLocalDatasource _localDatasource;
  final MessageRemoteDatasource _remoteDatasource;

  RealtimeChannel? _messageSubscription;
  final StreamController<MessageModel> _newMessageController =
      StreamController.broadcast();

  MessageRepository({
    required MessageLocalDatasource localDatasource,
    required MessageRemoteDatasource remoteDatasource,
  })  : _localDatasource = localDatasource,
        _remoteDatasource = remoteDatasource;

  /// Stream of new messages (realtime)
  Stream<MessageModel> get newMessageStream => _newMessageController.stream;

  /// Get all conversations for a user
  Future<List<ConversationModel>> getConversations(String userId) async {
    // Get local first
    final localConversations = await _localDatasource.getConversations(userId);
    if (localConversations.isNotEmpty) {
      _syncMessagesInBackground(userId);
      return localConversations;
    }

    if (ConnectivityService.isOnline) {
      try {
        final messages = await _remoteDatasource.getUserMessages(userId);
        for (final message in messages) {
          await _localDatasource.saveMessage(message);
        }
        return _localDatasource.getConversations(userId);
      } catch (e) {
        return localConversations;
      }
    }

    return localConversations;
  }

  /// Sync messages in background
  Future<void> _syncMessagesInBackground(String userId) async {
    if (!ConnectivityService.isOnline) return;

    try {
      final lastSync = await _localDatasource.getLastSyncTime();
      List<MessageModel> newMessages;

      if (lastSync != null) {
        newMessages =
            await _remoteDatasource.getMessagesUpdatedAfter(userId, lastSync);
      } else {
        newMessages =
            await _remoteDatasource.getUserMessages(userId, limit: 100);
      }

      for (final message in newMessages) {
        await _localDatasource.saveMessage(message);
      }
    } catch (e) {
      // Silently fail
    }
  }

  /// Get messages in a conversation
  Future<List<MessageModel>> getConversation(
      String userId, String otherUserId) async {
    final localMessages =
        await _localDatasource.getConversation(userId, otherUserId);
    if (localMessages.isNotEmpty) return localMessages;

    if (ConnectivityService.isOnline) {
      try {
        final messages =
            await _remoteDatasource.getConversation(userId, otherUserId);
        for (final message in messages) {
          await _localDatasource.saveMessage(message);
        }
        return messages;
      } catch (e) {
        return localMessages;
      }
    }

    return localMessages;
  }

  /// Get unread message count
  Future<int> getUnreadCount(String userId) async {
    final localCount = await _localDatasource.getUnreadCount(userId);

    if (ConnectivityService.isOnline) {
      try {
        return _remoteDatasource.getUnreadCount(userId);
      } catch (e) {
        return localCount;
      }
    }

    return localCount;
  }

  /// Send a message (offline-first)
  Future<MessageModel> sendMessage(MessageModel message) async {
    // Save locally first
    await _localDatasource.saveMessage(message);

    if (ConnectivityService.isOnline) {
      try {
        final sent = await _remoteDatasource.sendMessage(message);
        // Update local with server response
        await _localDatasource.saveMessage(sent);
        await _localDatasource.markAsSynced(message.id);
        return sent;
      } catch (e) {
        await _localDatasource.addToPendingSync(message);
        return message;
      }
    } else {
      await _localDatasource.addToPendingSync(message);
      return message;
    }
  }

  /// Mark message as read
  Future<void> markAsRead(String id) async {
    await _localDatasource.markAsRead(id);

    if (ConnectivityService.isOnline) {
      try {
        await _remoteDatasource.markAsRead(id);
      } catch (e) {
        // Silently fail
      }
    }
  }

  /// Mark conversation as read
  Future<void> markConversationAsRead(String userId, String senderId) async {
    await _localDatasource.markConversationAsRead(userId, senderId);

    if (ConnectivityService.isOnline) {
      try {
        await _remoteDatasource.markConversationAsRead(userId, senderId);
      } catch (e) {
        // Silently fail
      }
    }
  }

  /// Sync pending messages
  Future<int> syncPendingMessages() async {
    if (!ConnectivityService.isOnline) return 0;

    final pending = await _localDatasource.getPendingSyncMessages();
    if (pending.isEmpty) return 0;

    int synced = 0;
    for (final message in pending) {
      try {
        await _remoteDatasource.sendMessage(message);
        await _localDatasource.markAsSynced(message.id);
        synced++;
      } catch (e) {
        // Continue with next
      }
    }

    return synced;
  }

  /// Get contacts list
  Future<List<Map<String, dynamic>>> getContacts(
      String userId, String userRole) async {
    if (ConnectivityService.isOnline) {
      try {
        return _remoteDatasource.getContacts(userId, userRole);
      } catch (e) {
        return [];
      }
    }
    return [];
  }

  /// Search messages
  Future<List<MessageModel>> searchMessages(String userId, String query) async {
    return _localDatasource.searchMessages(userId, query);
  }

  /// Delete a message
  Future<void> deleteMessage(String id) async {
    await _localDatasource.deleteMessage(id);

    if (ConnectivityService.isOnline) {
      try {
        await _remoteDatasource.deleteMessage(id);
      } catch (e) {
        // Silently fail
      }
    }
  }

  /// Subscribe to realtime messages
  void subscribeToMessages(String userId) {
    _messageSubscription?.unsubscribe();
    _messageSubscription = _remoteDatasource.subscribeToMessages(
      userId,
      (message) async {
        await _localDatasource.saveMessage(message);
        _newMessageController.add(message);
      },
    );
  }

  /// Unsubscribe from realtime messages
  void unsubscribeFromMessages() {
    _messageSubscription?.unsubscribe();
    _messageSubscription = null;
  }

  /// Get pending sync count
  Future<int> getPendingSyncCount() async {
    final pending = await _localDatasource.getPendingSyncMessages();
    return pending.length;
  }

  /// Force sync from server
  Future<void> syncFromServer(String userId) async {
    if (!ConnectivityService.isOnline) return;

    try {
      final messages = await _remoteDatasource.getUserMessages(userId);
      for (final message in messages) {
        await _localDatasource.saveMessage(message);
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Clear local cache
  Future<void> clearCache() async {
    await _localDatasource.clearAllMessages();
  }

  /// Dispose
  void dispose() {
    unsubscribeFromMessages();
    _newMessageController.close();
  }
}
