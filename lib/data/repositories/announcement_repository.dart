import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/announcement_model.dart';

/// Repository for announcement operations
class AnnouncementRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Fetch announcements for a user based on their role and school
  Future<List<AnnouncementModel>> getAnnouncements({
    required String userRole,
    String? schoolId,
    String? districtId,
    String? classId,
  }) async {
    try {
      var query = _supabase.from('announcements').select().or(
          'expires_at.is.null,expires_at.gt.${DateTime.now().toIso8601String()}');

      // Filter by audience based on role
      final audiences = ['all', userRole];
      if (classId != null) audiences.add('class_specific');
      if (schoolId != null) audiences.add('school_specific');
      if (districtId != null) audiences.add('district_specific');

      query = query.inFilter('audience', audiences);

      final response = await query
          .order('is_pinned', ascending: false)
          .order('created_at', ascending: false)
          .limit(50);

      return (response as List)
          .map((json) => AnnouncementModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch announcements: $e');
    }
  }

  /// Get a single announcement by ID
  Future<AnnouncementModel> getAnnouncement(String id) async {
    try {
      final response =
          await _supabase.from('announcements').select().eq('id', id).single();

      // Increment view count
      await _supabase.from('announcements').update(
          {'view_count': (response['view_count'] ?? 0) + 1}).eq('id', id);

      return AnnouncementModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch announcement: $e');
    }
  }

  /// Create a new announcement
  Future<AnnouncementModel> createAnnouncement({
    required String title,
    required String content,
    required AnnouncementPriority priority,
    required AnnouncementAudience audience,
    required String authorId,
    required String authorName,
    required String authorRole,
    DateTime? expiresAt,
    String? targetId,
    List<String>? attachments,
    bool isPinned = false,
  }) async {
    try {
      final data = {
        'title': title,
        'content': content,
        'priority': priority.name,
        'audience': audience.name,
        'author_id': authorId,
        'author_name': authorName,
        'author_role': authorRole,
        'created_at': DateTime.now().toIso8601String(),
        'expires_at': expiresAt?.toIso8601String(),
        'target_id': targetId,
        'attachments': attachments,
        'is_pinned': isPinned,
        'view_count': 0,
      };

      final response =
          await _supabase.from('announcements').insert(data).select().single();

      return AnnouncementModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create announcement: $e');
    }
  }

  /// Update an announcement
  Future<AnnouncementModel> updateAnnouncement({
    required String id,
    String? title,
    String? content,
    AnnouncementPriority? priority,
    AnnouncementAudience? audience,
    DateTime? expiresAt,
    String? targetId,
    List<String>? attachments,
    bool? isPinned,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (title != null) data['title'] = title;
      if (content != null) data['content'] = content;
      if (priority != null) data['priority'] = priority.name;
      if (audience != null) data['audience'] = audience.name;
      if (expiresAt != null) data['expires_at'] = expiresAt.toIso8601String();
      if (targetId != null) data['target_id'] = targetId;
      if (attachments != null) data['attachments'] = attachments;
      if (isPinned != null) data['is_pinned'] = isPinned;

      final response = await _supabase
          .from('announcements')
          .update(data)
          .eq('id', id)
          .select()
          .single();

      return AnnouncementModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update announcement: $e');
    }
  }

  /// Delete an announcement
  Future<void> deleteAnnouncement(String id) async {
    try {
      await _supabase.from('announcements').delete().eq('id', id);
    } catch (e) {
      throw Exception('Failed to delete announcement: $e');
    }
  }

  /// Toggle pin status
  Future<void> togglePin(String id, bool isPinned) async {
    try {
      await _supabase
          .from('announcements')
          .update({'is_pinned': isPinned}).eq('id', id);
    } catch (e) {
      throw Exception('Failed to toggle pin: $e');
    }
  }

  /// Subscribe to real-time announcements
  Stream<List<AnnouncementModel>> subscribeToAnnouncements() {
    return _supabase
        .from('announcements')
        .stream(primaryKey: ['id'])
        .order('is_pinned', ascending: false)
        .order('created_at', ascending: false)
        .map((data) =>
            data.map((json) => AnnouncementModel.fromJson(json)).toList());
  }
}
