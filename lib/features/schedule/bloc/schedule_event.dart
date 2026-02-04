import 'package:equatable/equatable.dart';

/// Schedule Events
abstract class ScheduleEvent extends Equatable {
  const ScheduleEvent();

  @override
  List<Object?> get props => [];
}

/// Load schedule for a class
class LoadClassSchedule extends ScheduleEvent {
  final String classId;
  final String className;
  final bool forceSync;

  const LoadClassSchedule({
    required this.classId,
    required this.className,
    this.forceSync = false,
  });

  @override
  List<Object?> get props => [classId, className, forceSync];
}

/// Load schedule for a student (all enrolled classes)
class LoadStudentSchedule extends ScheduleEvent {
  final String studentId;

  const LoadStudentSchedule({required this.studentId});

  @override
  List<Object?> get props => [studentId];
}

/// Load schedule for a teacher (all classes they teach)
class LoadTeacherSchedule extends ScheduleEvent {
  final String teacherId;

  const LoadTeacherSchedule({required this.teacherId});

  @override
  List<Object?> get props => [teacherId];
}

/// Subscribe to real-time schedule updates
class SubscribeToScheduleUpdates extends ScheduleEvent {
  final String classId;

  const SubscribeToScheduleUpdates({required this.classId});

  @override
  List<Object?> get props => [classId];
}

/// Unsubscribe from real-time updates
class UnsubscribeFromScheduleUpdates extends ScheduleEvent {
  const UnsubscribeFromScheduleUpdates();
}

/// Schedule updated from real-time subscription
class ScheduleUpdatedFromServer extends ScheduleEvent {
  final String classId;

  const ScheduleUpdatedFromServer({required this.classId});

  @override
  List<Object?> get props => [classId];
}

/// Sync schedule now (manual refresh)
class SyncScheduleNow extends ScheduleEvent {
  const SyncScheduleNow();
}

/// Clear schedule cache
class ClearScheduleCache extends ScheduleEvent {
  const ClearScheduleCache();
}
