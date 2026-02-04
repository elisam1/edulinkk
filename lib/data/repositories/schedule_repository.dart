import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/schedule_model.dart';

/// Schedule Repository
/// Handles schedule data with auto-sync capability
class ScheduleRepository {
  final SupabaseClient _supabase = Supabase.instance.client;
  static const String _cacheBoxName = 'schedule_cache';
  static const Duration _syncInterval = Duration(minutes: 5);

  Box? _cacheBox;

  /// Initialize the repository
  Future<void> init() async {
    if (!Hive.isBoxOpen(_cacheBoxName)) {
      _cacheBox = await Hive.openBox(_cacheBoxName);
    } else {
      _cacheBox = Hive.box(_cacheBoxName);
    }
  }

  /// Get schedule for a class (with auto-sync)
  /// First returns cached data, then syncs from server
  Future<ClassSchedule?> getClassSchedule(
    String classId,
    String className, {
    bool forceSync = false,
  }) async {
    await init();

    // Check cache first
    ClassSchedule? cached = _getCachedSchedule(classId);

    // Return cached if valid and not forced sync
    if (cached != null && !forceSync) {
      final timeSinceSync = DateTime.now().difference(cached.lastSynced);
      if (timeSinceSync < _syncInterval) {
        return cached;
      }
    }

    // Sync from server
    try {
      final schedule = await _syncScheduleFromServer(classId, className);
      if (schedule != null) {
        await _cacheSchedule(schedule);
        return schedule;
      }
    } catch (e) {
      debugPrint('Failed to sync schedule: $e');
    }

    // Return cached even if stale
    return cached;
  }

  /// Get schedule for a student (based on enrolled classes)
  Future<List<ClassSchedule>> getStudentSchedules(String studentId) async {
    await init();

    try {
      // Get student's enrolled classes
      final enrollmentResponse = await _supabase
          .from('student_enrollments')
          .select('class_id, classes(id, name)')
          .eq('student_id', studentId);

      final List<ClassSchedule> schedules = [];

      for (final enrollment in enrollmentResponse) {
        final classId = enrollment['class_id'] as String;
        final className =
            enrollment['classes']?['name'] as String? ?? 'Unknown';

        final schedule = await getClassSchedule(classId, className);
        if (schedule != null) {
          schedules.add(schedule);
        }
      }

      return schedules;
    } catch (e) {
      debugPrint('Failed to get student schedules: $e');
      return [];
    }
  }

  /// Get schedule for a teacher's classes
  Future<List<ClassSchedule>> getTeacherSchedules(String teacherId) async {
    await init();

    try {
      // Get teacher's classes
      final classesResponse = await _supabase
          .from('classes')
          .select('id, name')
          .eq('teacher_id', teacherId);

      final List<ClassSchedule> schedules = [];

      for (final classItem in classesResponse) {
        final classId = classItem['id'] as String;
        final className = classItem['name'] as String;

        final schedule = await getClassSchedule(classId, className);
        if (schedule != null) {
          schedules.add(schedule);
        }
      }

      return schedules;
    } catch (e) {
      debugPrint('Failed to get teacher schedules: $e');
      return [];
    }
  }

  /// Create or update schedule entries (for teachers)
  Future<bool> saveScheduleEntry(ScheduleModel entry) async {
    try {
      if (entry.id.isEmpty) {
        // Create new entry
        await _supabase.from('schedules').insert(entry.toInsertJson());
      } else {
        // Update existing entry
        await _supabase
            .from('schedules')
            .update(entry.toInsertJson())
            .eq('id', entry.id);
      }

      // Invalidate cache for this class
      await _invalidateCache(entry.classId);

      // Notify enrolled students (real-time sync)
      await _notifyScheduleChange(entry.classId);

      return true;
    } catch (e) {
      debugPrint('Failed to save schedule entry: $e');
      return false;
    }
  }

  /// Delete a schedule entry
  Future<bool> deleteScheduleEntry(String entryId, String classId) async {
    try {
      await _supabase.from('schedules').delete().eq('id', entryId);

      // Invalidate cache
      await _invalidateCache(classId);

      // Notify enrolled students
      await _notifyScheduleChange(classId);

      return true;
    } catch (e) {
      debugPrint('Failed to delete schedule entry: $e');
      return false;
    }
  }

  /// Save entire schedule for a class (bulk operation)
  Future<bool> saveClassSchedule(
    String classId,
    String teacherId,
    List<ScheduleModel> entries,
  ) async {
    try {
      // Delete existing schedule for this class
      await _supabase.from('schedules').delete().eq('class_id', classId);

      // Insert all new entries
      if (entries.isNotEmpty) {
        final data = entries.map((e) => e.toInsertJson()).toList();
        await _supabase.from('schedules').insert(data);
      }

      // Invalidate cache
      await _invalidateCache(classId);

      // Notify enrolled students
      await _notifyScheduleChange(classId);

      return true;
    } catch (e) {
      debugPrint('Failed to save class schedule: $e');
      return false;
    }
  }

  /// Setup real-time subscription for schedule updates
  RealtimeChannel subscribeToScheduleChanges(
    String classId,
    Function(List<ScheduleModel>) onUpdate,
  ) {
    return _supabase
        .channel('schedule_$classId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'schedules',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'class_id',
            value: classId,
          ),
          callback: (payload) async {
            // Re-fetch the schedule when changes occur
            final className = _getCachedSchedule(classId)?.className ?? 'Class';
            final schedule = await _syncScheduleFromServer(classId, className);
            if (schedule != null) {
              await _cacheSchedule(schedule);
              onUpdate(schedule.entries);
            }
          },
        )
        .subscribe();
  }

  /// Unsubscribe from real-time updates
  Future<void> unsubscribeFromChanges(RealtimeChannel channel) async {
    await _supabase.removeChannel(channel);
  }

  // Private methods

  ClassSchedule? _getCachedSchedule(String classId) {
    try {
      final cached = _cacheBox?.get('schedule_$classId');
      if (cached != null) {
        return ClassSchedule.fromJson(
          jsonDecode(cached as String) as Map<String, dynamic>,
        );
      }
    } catch (e) {
      debugPrint('Failed to read cached schedule: $e');
    }
    return null;
  }

  Future<void> _cacheSchedule(ClassSchedule schedule) async {
    try {
      await _cacheBox?.put(
        'schedule_${schedule.classId}',
        jsonEncode(schedule.toJson()),
      );
    } catch (e) {
      debugPrint('Failed to cache schedule: $e');
    }
  }

  Future<void> _invalidateCache(String classId) async {
    try {
      await _cacheBox?.delete('schedule_$classId');
    } catch (e) {
      debugPrint('Failed to invalidate cache: $e');
    }
  }

  Future<ClassSchedule?> _syncScheduleFromServer(
    String classId,
    String className,
  ) async {
    try {
      final response = await _supabase.from('schedules').select('''
            id,
            class_id,
            teacher_id,
            subject,
            day_of_week,
            start_time,
            end_time,
            room,
            is_break,
            created_at,
            updated_at,
            teachers (full_name)
          ''').eq('class_id', classId).order('day_of_week').order('start_time');

      final entries = (response as List)
          .map((e) => ScheduleModel.fromJson(e as Map<String, dynamic>))
          .toList();

      return ClassSchedule(
        classId: classId,
        className: className,
        entries: entries,
        lastSynced: DateTime.now(),
      );
    } catch (e) {
      debugPrint('Failed to sync from server: $e');
      return null;
    }
  }

  Future<void> _notifyScheduleChange(String classId) async {
    try {
      // Insert a notification for all students enrolled in this class
      // This triggers real-time updates on student devices
      await _supabase.from('schedule_notifications').insert({
        'class_id': classId,
        'type': 'schedule_updated',
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      // Non-critical, don't throw
      debugPrint('Failed to send schedule notification: $e');
    }
  }

  /// Clear all cached schedules
  Future<void> clearCache() async {
    await init();
    await _cacheBox?.clear();
  }
}
