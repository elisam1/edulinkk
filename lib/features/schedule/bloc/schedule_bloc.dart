import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../data/repositories/schedule_repository.dart';
import '../../../data/models/schedule_model.dart';
import 'schedule_event.dart';
import 'schedule_state.dart';

/// Schedule BLoC
/// Manages schedule state with auto-sync capability
class ScheduleBloc extends Bloc<ScheduleEvent, ScheduleState> {
  final ScheduleRepository _repository;
  RealtimeChannel? _subscription;

  // Store current context for re-syncing
  String? _currentStudentId;
  String? _currentTeacherId;
  final List<String> _subscribedClassIds = [];

  ScheduleBloc({ScheduleRepository? repository})
      : _repository = repository ?? ScheduleRepository(),
        super(const ScheduleInitial()) {
    on<LoadStudentSchedule>(_onLoadStudentSchedule);
    on<LoadTeacherSchedule>(_onLoadTeacherSchedule);
    on<LoadClassSchedule>(_onLoadClassSchedule);
    on<SubscribeToScheduleUpdates>(_onSubscribe);
    on<UnsubscribeFromScheduleUpdates>(_onUnsubscribe);
    on<ScheduleUpdatedFromServer>(_onScheduleUpdated);
    on<SyncScheduleNow>(_onSyncNow);
    on<ClearScheduleCache>(_onClearCache);
  }

  Future<void> _onLoadStudentSchedule(
    LoadStudentSchedule event,
    Emitter<ScheduleState> emit,
  ) async {
    _currentStudentId = event.studentId;
    _currentTeacherId = null;

    emit(const ScheduleLoading());

    try {
      final schedules = await _repository.getStudentSchedules(event.studentId);

      emit(ScheduleLoaded(
        schedules: schedules,
        lastSynced: DateTime.now(),
      ));

      // Subscribe to updates for all classes
      for (final schedule in schedules) {
        if (!_subscribedClassIds.contains(schedule.classId)) {
          add(SubscribeToScheduleUpdates(classId: schedule.classId));
        }
      }
    } catch (e) {
      emit(ScheduleError(message: 'Failed to load schedule: $e'));
    }
  }

  Future<void> _onLoadTeacherSchedule(
    LoadTeacherSchedule event,
    Emitter<ScheduleState> emit,
  ) async {
    _currentTeacherId = event.teacherId;
    _currentStudentId = null;

    emit(const ScheduleLoading());

    try {
      final schedules = await _repository.getTeacherSchedules(event.teacherId);

      emit(ScheduleLoaded(
        schedules: schedules,
        lastSynced: DateTime.now(),
      ));
    } catch (e) {
      emit(ScheduleError(message: 'Failed to load schedule: $e'));
    }
  }

  Future<void> _onLoadClassSchedule(
    LoadClassSchedule event,
    Emitter<ScheduleState> emit,
  ) async {
    final currentState = state;

    if (currentState is ScheduleLoaded && !event.forceSync) {
      // Show syncing state while keeping current data
      emit(ScheduleSyncing(currentSchedules: currentState.schedules));
    } else {
      emit(const ScheduleLoading());
    }

    try {
      final schedule = await _repository.getClassSchedule(
        event.classId,
        event.className,
        forceSync: event.forceSync,
      );

      if (schedule != null) {
        List<ClassSchedule> schedules = [];

        if (currentState is ScheduleLoaded) {
          // Update existing list
          schedules = currentState.schedules
              .where((s) => s.classId != event.classId)
              .toList();
        }

        schedules.add(schedule);

        emit(ScheduleLoaded(
          schedules: schedules,
          lastSynced: DateTime.now(),
          isSubscribed: _subscribedClassIds.contains(event.classId),
        ));
      } else {
        emit(const ScheduleError(message: 'Schedule not found'));
      }
    } catch (e) {
      emit(ScheduleError(message: 'Failed to load schedule: $e'));
    }
  }

  Future<void> _onSubscribe(
    SubscribeToScheduleUpdates event,
    Emitter<ScheduleState> emit,
  ) async {
    if (_subscribedClassIds.contains(event.classId)) return;

    _subscribedClassIds.add(event.classId);

    _subscription = _repository.subscribeToScheduleChanges(
      event.classId,
      (updatedEntries) {
        add(ScheduleUpdatedFromServer(classId: event.classId));
      },
    );

    if (state is ScheduleLoaded) {
      emit((state as ScheduleLoaded).copyWith(isSubscribed: true));
    }
  }

  Future<void> _onUnsubscribe(
    UnsubscribeFromScheduleUpdates event,
    Emitter<ScheduleState> emit,
  ) async {
    if (_subscription != null) {
      await _repository.unsubscribeFromChanges(_subscription!);
      _subscription = null;
    }
    _subscribedClassIds.clear();

    if (state is ScheduleLoaded) {
      emit((state as ScheduleLoaded).copyWith(isSubscribed: false));
    }
  }

  Future<void> _onScheduleUpdated(
    ScheduleUpdatedFromServer event,
    Emitter<ScheduleState> emit,
  ) async {
    // Re-sync when server sends update
    if (_currentStudentId != null) {
      add(LoadStudentSchedule(studentId: _currentStudentId!));
    } else if (_currentTeacherId != null) {
      add(LoadTeacherSchedule(teacherId: _currentTeacherId!));
    }
  }

  Future<void> _onSyncNow(
    SyncScheduleNow event,
    Emitter<ScheduleState> emit,
  ) async {
    if (_currentStudentId != null) {
      add(LoadStudentSchedule(studentId: _currentStudentId!));
    } else if (_currentTeacherId != null) {
      add(LoadTeacherSchedule(teacherId: _currentTeacherId!));
    }
  }

  Future<void> _onClearCache(
    ClearScheduleCache event,
    Emitter<ScheduleState> emit,
  ) async {
    await _repository.clearCache();
    emit(const ScheduleInitial());
  }

  @override
  Future<void> close() {
    add(const UnsubscribeFromScheduleUpdates());
    return super.close();
  }
}
