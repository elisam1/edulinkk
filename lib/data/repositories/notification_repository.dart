import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/notification_model.dart';

/// Repository for notification operations
class NotificationRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Fetch all notifications for a user
  Future<List<NotificationModel>> getNotifications(String userId) async {
    try {
      final response = await _supabase
          .from('notifications')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(50);

      return (response as List)
          .map((json) => NotificationModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch notifications: $e');
    }
  }

  /// Fetch unread notifications count
  Future<int> getUnreadCount(String userId) async {
    try {
      final response = await _supabase
          .from('notifications')
          .select('id')
          .eq('user_id', userId)
          .eq('is_read', false);

      return (response as List).length;
    } catch (e) {
      return 0;
    }
  }

  /// Mark a notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      await _supabase
          .from('notifications')
          .update({'is_read': true}).eq('id', notificationId);
    } catch (e) {
      throw Exception('Failed to mark notification as read: $e');
    }
  }

  /// Mark all notifications as read for a user
  Future<void> markAllAsRead(String userId) async {
    try {
      await _supabase
          .from('notifications')
          .update({'is_read': true})
          .eq('user_id', userId)
          .eq('is_read', false);
    } catch (e) {
      throw Exception('Failed to mark all notifications as read: $e');
    }
  }

  /// Delete a notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _supabase.from('notifications').delete().eq('id', notificationId);
    } catch (e) {
      throw Exception('Failed to delete notification: $e');
    }
  }

  /// Clear all notifications for a user
  Future<void> clearAllNotifications(String userId) async {
    try {
      await _supabase.from('notifications').delete().eq('user_id', userId);
    } catch (e) {
      throw Exception('Failed to clear notifications: $e');
    }
  }

  /// Create a notification
  Future<NotificationModel> createNotification({
    required String userId,
    required String title,
    required String body,
    required NotificationType type,
    String? targetId,
    String? targetType,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final data = {
        'user_id': userId,
        'title': title,
        'body': body,
        'type': type.value,
        'is_read': false,
        'target_id': targetId,
        'target_type': targetType,
        'metadata': metadata,
        'created_at': DateTime.now().toIso8601String(),
      };

      final response =
          await _supabase.from('notifications').insert(data).select().single();

      return NotificationModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create notification: $e');
    }
  }

  /// Send notification to multiple users
  Future<void> sendBulkNotifications({
    required List<String> userIds,
    required String title,
    required String body,
    required NotificationType type,
    String? targetId,
    String? targetType,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final notifications = userIds
          .map((userId) => {
                'user_id': userId,
                'title': title,
                'body': body,
                'type': type.value,
                'is_read': false,
                'target_id': targetId,
                'target_type': targetType,
                'metadata': metadata,
                'created_at': DateTime.now().toIso8601String(),
              })
          .toList();

      await _supabase.from('notifications').insert(notifications);
    } catch (e) {
      throw Exception('Failed to send bulk notifications: $e');
    }
  }

  /// Subscribe to real-time notifications
  Stream<List<NotificationModel>> subscribeToNotifications(String userId) {
    return _supabase
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .map((data) =>
            data.map((json) => NotificationModel.fromJson(json)).toList());
  }
}
