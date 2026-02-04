import 'package:equatable/equatable.dart';

/// Schedule Entry Model
/// Represents a single schedule entry/period
class ScheduleModel extends Equatable {
  final String id;
  final String classId;
  final String teacherId;
  final String? teacherName;
  final String subject;
  final int dayOfWeek; // 1 = Monday, 5 = Friday
  final String startTime; // Format: "08:00"
  final String endTime; // Format: "08:45"
  final String? room;
  final bool isBreak;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const ScheduleModel({
    required this.id,
    required this.classId,
    required this.teacherId,
    this.teacherName,
    required this.subject,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    this.room,
    this.isBreak = false,
    required this.createdAt,
    this.updatedAt,
  });

  /// Create ScheduleModel from JSON (Supabase response)
  factory ScheduleModel.fromJson(Map<String, dynamic> json) {
    return ScheduleModel(
      id: json['id'] as String,
      classId: json['class_id'] as String,
      teacherId: json['teacher_id'] as String? ?? '',
      teacherName: json['teachers'] != null
          ? json['teachers']['full_name'] as String?
          : json['teacher_name'] as String?,
      subject: json['subject'] as String,
      dayOfWeek: json['day_of_week'] as int,
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      room: json['room'] as String?,
      isBreak: json['is_break'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  /// Convert ScheduleModel to JSON for database storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'class_id': classId,
      'teacher_id': teacherId,
      'subject': subject,
      'day_of_week': dayOfWeek,
      'start_time': startTime,
      'end_time': endTime,
      'room': room,
      'is_break': isBreak,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Convert ScheduleModel to JSON for inserting (without id)
  Map<String, dynamic> toInsertJson() {
    return {
      'class_id': classId,
      'teacher_id': teacherId,
      'subject': subject,
      'day_of_week': dayOfWeek,
      'start_time': startTime,
      'end_time': endTime,
      'room': room,
      'is_break': isBreak,
    };
  }

  /// Create a copy with updated fields
  ScheduleModel copyWith({
    String? id,
    String? classId,
    String? teacherId,
    String? teacherName,
    String? subject,
    int? dayOfWeek,
    String? startTime,
    String? endTime,
    String? room,
    bool? isBreak,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ScheduleModel(
      id: id ?? this.id,
      classId: classId ?? this.classId,
      teacherId: teacherId ?? this.teacherId,
      teacherName: teacherName ?? this.teacherName,
      subject: subject ?? this.subject,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      room: room ?? this.room,
      isBreak: isBreak ?? this.isBreak,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Get day name from day of week number
  String get dayName {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ];
    return days[dayOfWeek - 1];
  }

  /// Get formatted time range (e.g., "08:00 - 08:45")
  String get timeRange => '$startTime - $endTime';

  /// Check if this period is currently active
  bool get isCurrentPeriod {
    final now = DateTime.now();
    if (now.weekday != dayOfWeek) return false;

    final currentTime =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    return currentTime.compareTo(startTime) >= 0 &&
        currentTime.compareTo(endTime) <= 0;
  }

  @override
  List<Object?> get props => [
        id,
        classId,
        teacherId,
        teacherName,
        subject,
        dayOfWeek,
        startTime,
        endTime,
        room,
        isBreak,
        createdAt,
        updatedAt,
      ];

  @override
  String toString() {
    return 'ScheduleModel(id: $id, subject: $subject, dayOfWeek: $dayOfWeek, '
        'startTime: $startTime, endTime: $endTime, room: $room)';
  }
}

/// Class Schedule - represents a full week schedule for a class
class ClassSchedule {
  final String classId;
  final String className;
  final List<ScheduleModel> entries;
  final DateTime lastSynced;

  const ClassSchedule({
    required this.classId,
    required this.className,
    required this.entries,
    required this.lastSynced,
  });

  /// Get entries for a specific day
  List<ScheduleModel> getEntriesForDay(int dayOfWeek) {
    return entries.where((e) => e.dayOfWeek == dayOfWeek).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
  }

  /// Get today's schedule
  List<ScheduleModel> get todaySchedule {
    final today = DateTime.now().weekday;
    if (today > 5) return []; // Weekend
    return getEntriesForDay(today);
  }

  /// Get current period
  ScheduleModel? get currentPeriod {
    return entries.where((e) => e.isCurrentPeriod).firstOrNull;
  }

  /// Get next period
  ScheduleModel? get nextPeriod {
    final now = DateTime.now();
    if (now.weekday > 5) return null; // Weekend

    final currentTime =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final todayEntries = getEntriesForDay(now.weekday);

    for (final entry in todayEntries) {
      if (entry.startTime.compareTo(currentTime) > 0) {
        return entry;
      }
    }
    return null;
  }

  /// Convert to JSON for local storage
  Map<String, dynamic> toJson() {
    return {
      'class_id': classId,
      'class_name': className,
      'entries': entries.map((e) => e.toJson()).toList(),
      'last_synced': lastSynced.toIso8601String(),
    };
  }

  /// Create from JSON (local storage)
  factory ClassSchedule.fromJson(Map<String, dynamic> json) {
    return ClassSchedule(
      classId: json['class_id'] as String,
      className: json['class_name'] as String,
      entries: (json['entries'] as List)
          .map((e) => ScheduleModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      lastSynced: DateTime.parse(json['last_synced'] as String),
    );
  }
}
