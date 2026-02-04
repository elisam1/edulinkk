import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Notification type enum
enum NotificationType {
  attendance,
  message,
  announcement,
  quiz,
  library,
  system,
}

extension NotificationTypeExtension on NotificationType {
  String get value {
    switch (this) {
      case NotificationType.attendance:
        return 'attendance';
      case NotificationType.message:
        return 'message';
      case NotificationType.announcement:
        return 'announcement';
      case NotificationType.quiz:
        return 'quiz';
      case NotificationType.library:
        return 'library';
      case NotificationType.system:
        return 'system';
    }
  }

  static NotificationType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'attendance':
        return NotificationType.attendance;
      case 'message':
        return NotificationType.message;
      case 'announcement':
        return NotificationType.announcement;
      case 'quiz':
        return NotificationType.quiz;
      case 'library':
        return NotificationType.library;
      default:
        return NotificationType.system;
    }
  }
}

/// Notification model
class NotificationModel extends Equatable {
  final String id;
  final String userId;
  final String title;
  final String? body;
  final NotificationType type;
  final Map<String, dynamic>? data;
  final bool isRead;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    this.body,
    this.type = NotificationType.system,
    this.data,
    this.isRead = false,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      body: json['body'] as String?,
      type: NotificationTypeExtension.fromString(
          json['type'] as String? ?? 'system'),
      data: json['data'] as Map<String, dynamic>?,
      isRead: json['is_read'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'body': body,
      'type': type.value,
      'data': data,
      'is_read': isRead,
      'created_at': createdAt.toIso8601String(),
    };
  }

  NotificationModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? body,
    NotificationType? type,
    Map<String, dynamic>? data,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      data: data ?? this.data,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Get color based on notification type
  Color get color {
    switch (type) {
      case NotificationType.attendance:
        return Colors.blue;
      case NotificationType.message:
        return Colors.green;
      case NotificationType.announcement:
        return Colors.orange;
      case NotificationType.quiz:
        return Colors.purple;
      case NotificationType.library:
        return Colors.teal;
      case NotificationType.system:
        return Colors.grey;
    }
  }

  /// Get icon based on notification type
  IconData get icon {
    switch (type) {
      case NotificationType.attendance:
        return Icons.calendar_today;
      case NotificationType.message:
        return Icons.message;
      case NotificationType.announcement:
        return Icons.campaign;
      case NotificationType.quiz:
        return Icons.quiz;
      case NotificationType.library:
        return Icons.library_books;
      case NotificationType.system:
        return Icons.notifications;
    }
  }

  /// Get relative time string
  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  /// Get target ID from data
  String? get targetId => data?['target_id'] as String?;

  @override
  List<Object?> get props => [
        id,
        userId,
        title,
        body,
        type,
        data,
        isRead,
        createdAt,
      ];
}
