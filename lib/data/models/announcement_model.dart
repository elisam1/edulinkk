import 'package:equatable/equatable.dart';

/// Priority levels for announcements
enum AnnouncementPriority {
  low,
  normal,
  high,
  urgent,
}

/// Audience type for announcements
enum AnnouncementAudience {
  all,
  teachers,
  students,
  parents,
  classSpecific,
  schoolSpecific,
  districtSpecific,
}

/// Announcement model
class AnnouncementModel extends Equatable {
  final String id;
  final String title;
  final String content;
  final AnnouncementPriority priority;
  final AnnouncementAudience audience;
  final String authorId;
  final String authorName;
  final String authorRole;
  final DateTime createdAt;
  final DateTime? expiresAt;
  final String? targetId;
  final List<String>? attachments;
  final bool isPinned;
  final int viewCount;

  const AnnouncementModel({
    required this.id,
    required this.title,
    required this.content,
    required this.priority,
    required this.audience,
    required this.authorId,
    required this.authorName,
    required this.authorRole,
    required this.createdAt,
    this.expiresAt,
    this.targetId,
    this.attachments,
    this.isPinned = false,
    this.viewCount = 0,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    return AnnouncementModel(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      priority: AnnouncementPriority.values.firstWhere(
        (e) => e.name == json['priority'],
        orElse: () => AnnouncementPriority.normal,
      ),
      audience: AnnouncementAudience.values.firstWhere(
        (e) => e.name == json['audience'],
        orElse: () => AnnouncementAudience.all,
      ),
      authorId: json['author_id'] as String,
      authorName: json['author_name'] as String? ?? 'Unknown',
      authorRole: json['author_role'] as String? ?? 'User',
      createdAt: DateTime.parse(json['created_at'] as String),
      expiresAt: json['expires_at'] != null
          ? DateTime.parse(json['expires_at'] as String)
          : null,
      targetId: json['target_id'] as String?,
      attachments: (json['attachments'] as List?)?.cast<String>(),
      isPinned: json['is_pinned'] as bool? ?? false,
      viewCount: json['view_count'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'priority': priority.name,
      'audience': audience.name,
      'author_id': authorId,
      'author_name': authorName,
      'author_role': authorRole,
      'created_at': createdAt.toIso8601String(),
      'expires_at': expiresAt?.toIso8601String(),
      'target_id': targetId,
      'attachments': attachments,
      'is_pinned': isPinned,
      'view_count': viewCount,
    };
  }

  AnnouncementModel copyWith({
    String? id,
    String? title,
    String? content,
    AnnouncementPriority? priority,
    AnnouncementAudience? audience,
    String? authorId,
    String? authorName,
    String? authorRole,
    DateTime? createdAt,
    DateTime? expiresAt,
    String? targetId,
    List<String>? attachments,
    bool? isPinned,
    int? viewCount,
  }) {
    return AnnouncementModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      priority: priority ?? this.priority,
      audience: audience ?? this.audience,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorRole: authorRole ?? this.authorRole,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      targetId: targetId ?? this.targetId,
      attachments: attachments ?? this.attachments,
      isPinned: isPinned ?? this.isPinned,
      viewCount: viewCount ?? this.viewCount,
    );
  }

  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inDays > 7) {
      return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);

  @override
  List<Object?> get props => [
        id,
        title,
        content,
        priority,
        audience,
        authorId,
        createdAt,
        expiresAt,
        isPinned,
      ];
}
