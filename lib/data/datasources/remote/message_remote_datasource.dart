import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/message_model.dart';

/// Remote datasource for messages using Supabase
class MessageRemoteDatasource {
  final SupabaseClient _client;

  MessageRemoteDatasource(this._client);

  /// Get messages for a user (sent or received)
  Future<List<MessageModel>> getUserMessages(String userId,
      {int? limit}) async {
    var query = _client
        .from('messages')
        .select('''
          *,
          sender:profiles!sender_id(full_name, role, avatar_url),
          recipient:profiles!recipient_id(full_name, role)
        ''')
        .or('sender_id.eq.$userId,recipient_id.eq.$userId')
        .order('created_at', ascending: false);

    if (limit != null) {
      query = query.limit(limit);
    }

    final response = await query;
    return (response as List)
        .map((json) => MessageModel.fromJson(json))
        .toList();
  }

  /// Get conversation between two users
  Future<List<MessageModel>> getConversation(
      String userId, String otherUserId) async {
    final response = await _client
        .from('messages')
        .select('''
          *,
          sender:profiles!sender_id(full_name, role, avatar_url),
          recipient:profiles!recipient_id(full_name, role)
        ''')
        .or('and(sender_id.eq.$userId,recipient_id.eq.$otherUserId),and(sender_id.eq.$otherUserId,recipient_id.eq.$userId)')
        .order('created_at', ascending: true);

    return (response as List)
        .map((json) => MessageModel.fromJson(json))
        .toList();
  }

  /// Get unread messages count
  Future<int> getUnreadCount(String userId) async {
    final response = await _client
        .from('messages')
        .select('id')
        .eq('recipient_id', userId)
        .eq('is_read', false);

    return (response as List).length;
  }

  /// Get a specific message
  Future<MessageModel?> getMessage(String id) async {
    final response = await _client.from('messages').select('''
          *,
          sender:profiles!sender_id(full_name, role, avatar_url),
          recipient:profiles!recipient_id(full_name, role)
        ''').eq('id', id).maybeSingle();

    if (response == null) return null;
    return MessageModel.fromJson(response);
  }

  /// Send a message
  Future<MessageModel> sendMessage(MessageModel message) async {
    final response = await _client
        .from('messages')
        .insert(message.toSupabaseJson())
        .select('''
          *,
          sender:profiles!sender_id(full_name, role, avatar_url),
          recipient:profiles!recipient_id(full_name, role)
        ''').single();

    return MessageModel.fromJson(response);
  }

  /// Mark message as read
  Future<void> markAsRead(String id) async {
    await _client.from('messages').update({
      'is_read': true,
      'read_at': DateTime.now().toIso8601String(),
    }).eq('id', id);
  }

  /// Mark all messages from a sender as read
  Future<void> markConversationAsRead(String userId, String senderId) async {
    await _client
        .from('messages')
        .update({
          'is_read': true,
          'read_at': DateTime.now().toIso8601String(),
        })
        .eq('recipient_id', userId)
        .eq('sender_id', senderId)
        .eq('is_read', false);
  }

  /// Delete a message
  Future<void> deleteMessage(String id) async {
    await _client.from('messages').delete().eq('id', id);
  }

  /// Get messages updated after a certain time (for sync)
  Future<List<MessageModel>> getMessagesUpdatedAfter(
      String userId, DateTime time) async {
    final response = await _client
        .from('messages')
        .select('''
          *,
          sender:profiles!sender_id(full_name, role, avatar_url),
          recipient:profiles!recipient_id(full_name, role)
        ''')
        .or('sender_id.eq.$userId,recipient_id.eq.$userId')
        .gt('created_at', time.toIso8601String())
        .order('created_at', ascending: true);

    return (response as List)
        .map((json) => MessageModel.fromJson(json))
        .toList();
  }

  /// Get contacts list (users who can be messaged)
  Future<List<Map<String, dynamic>>> getContacts(
      String userId, String userRole) async {
    // Logic varies by role:
    // - Teachers can message parents and other teachers
    // - Parents can message their child's teachers
    // - School admins can message anyone in their school

    List<String> allowedRoles;
    switch (userRole) {
      case 'teacher':
        // Teachers can message parents and other teachers in their school
        allowedRoles = ['parent', 'teacher'];
        break;
      case 'parent':
        // Parents can message teachers
        allowedRoles = ['teacher'];
        break;
      case 'school_admin':
        // Admins can message anyone
        allowedRoles = ['teacher', 'parent', 'student'];
        break;
      default:
        allowedRoles = ['teacher'];
    }

    final response = await _client
        .from('profiles')
        .select('id, full_name, role, avatar_url, email')
        .neq('id', userId)
        .inFilter('role', allowedRoles)
        .order('full_name', ascending: true);

    return List<Map<String, dynamic>>.from(response);
  }

  /// Subscribe to new messages (realtime)
  RealtimeChannel subscribeToMessages(
      String userId, Function(MessageModel) onMessage) {
    return _client
        .channel('messages:$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'recipient_id',
            value: userId,
          ),
          callback: (payload) async {
            // Fetch the full message with sender info
            final message = await getMessage(payload.newRecord['id']);
            if (message != null) {
              onMessage(message);
            }
          },
        )
        .subscribe();
  }
}
