import 'package:equatable/equatable.dart';
import '../../../data/models/schedule_model.dart';

/// Schedule States
abstract class ScheduleState extends Equatable {
  const ScheduleState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class ScheduleInitial extends ScheduleState {
  const ScheduleInitial();
}

/// Loading schedule data
class ScheduleLoading extends ScheduleState {
  const ScheduleLoading();
}

/// Schedule loaded successfully
class ScheduleLoaded extends ScheduleState {
  final List<ClassSchedule> schedules;
  final DateTime lastSynced;
  final bool isSubscribed;

  const ScheduleLoaded({
    required this.schedules,
    required this.lastSynced,
    this.isSubscribed = false,
  });

  /// Get today's combined schedule from all classes
  List<ScheduleModel> get todaySchedule {
    final today = DateTime.now().weekday;
    if (today > 5) return []; // Weekend

    final List<ScheduleModel> entries = [];
    for (final schedule in schedules) {
      entries.addAll(schedule.getEntriesForDay(today));
    }

    entries.sort((a, b) => a.startTime.compareTo(b.startTime));
    return entries;
  }

  /// Get current period
  ScheduleModel? get currentPeriod {
    for (final schedule in schedules) {
      final current = schedule.currentPeriod;
      if (current != null) return current;
    }
    return null;
  }

  /// Get next period
  ScheduleModel? get nextPeriod {
    for (final schedule in schedules) {
      final next = schedule.nextPeriod;
      if (next != null) return next;
    }
    return null;
  }

  ScheduleLoaded copyWith({
    List<ClassSchedule>? schedules,
    DateTime? lastSynced,
    bool? isSubscribed,
  }) {
    return ScheduleLoaded(
      schedules: schedules ?? this.schedules,
      lastSynced: lastSynced ?? this.lastSynced,
      isSubscribed: isSubscribed ?? this.isSubscribed,
    );
  }

  @override
  List<Object?> get props => [schedules, lastSynced, isSubscribed];
}

/// Error loading schedule
class ScheduleError extends ScheduleState {
  final String message;

  const ScheduleError({required this.message});

  @override
  List<Object?> get props => [message];
}

/// Schedule syncing in background
class ScheduleSyncing extends ScheduleState {
  final List<ClassSchedule> currentSchedules;

  const ScheduleSyncing({required this.currentSchedules});

  @override
  List<Object?> get props => [currentSchedules];
}
