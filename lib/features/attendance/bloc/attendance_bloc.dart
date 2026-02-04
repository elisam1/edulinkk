import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/attendance_repository.dart';
import '../../../data/models/attendance_model.dart';
import '../../../core/services/connectivity_service.dart';
import 'attendance_event.dart';
import 'attendance_state.dart';

/// BLoC for managing attendance state
class AttendanceBloc extends Bloc<AttendanceEvent, AttendanceState> {
  final AttendanceRepository _repository;
  StreamSubscription<bool>? _connectivitySubscription;

  AttendanceBloc({required AttendanceRepository repository})
      : _repository = repository,
        super(const AttendanceInitial()) {
    on<LoadStudentAttendance>(_onLoadStudentAttendance);
    on<LoadStudentAttendanceByDateRange>(_onLoadStudentAttendanceByDateRange);
    on<LoadClassAttendance>(_onLoadClassAttendance);
    on<MarkAttendance>(_onMarkAttendance);
    on<BatchMarkAttendance>(_onBatchMarkAttendance);
    on<UpdateAttendance>(_onUpdateAttendance);
    on<DeleteAttendance>(_onDeleteAttendance);
    on<ChangeSelectedDate>(_onChangeSelectedDate);
    on<SyncAttendance>(_onSyncAttendance);
    on<LoadAttendanceSummary>(_onLoadAttendanceSummary);
    on<FilterByStatus>(_onFilterByStatus);

    // Listen for connectivity changes
    _connectivitySubscription =
        ConnectivityService.onlineStream.listen((isOnline) {
      if (isOnline && state is AttendanceLoaded) {
        add(const SyncAttendance());
      }
    });
  }

  Future<void> _onLoadStudentAttendance(
    LoadStudentAttendance event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(const AttendanceLoading());

    try {
      final records = await _repository.getStudentAttendance(event.studentId);
      final summary = await _repository.getStudentSummary(event.studentId);
      final pendingCount = await _repository.getPendingSyncCount();

      emit(AttendanceLoaded(
        records: records,
        summary: summary,
        selectedDate: DateTime.now(),
        studentId: event.studentId,
        pendingSyncCount: pendingCount,
        isOffline: !ConnectivityService.isOnline,
      ));
    } catch (e) {
      emit(AttendanceError('Failed to load attendance: $e'));
    }
  }

  Future<void> _onLoadStudentAttendanceByDateRange(
    LoadStudentAttendanceByDateRange event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(const AttendanceLoading());

    try {
      final records = await _repository.getStudentAttendanceByDateRange(
        event.studentId,
        event.startDate,
        event.endDate,
      );
      final summary = await _repository.getStudentSummary(event.studentId);

      emit(AttendanceLoaded(
        records: records,
        summary: summary,
        selectedDate: event.startDate,
        studentId: event.studentId,
        isOffline: !ConnectivityService.isOnline,
      ));
    } catch (e) {
      emit(AttendanceError('Failed to load attendance: $e'));
    }
  }

  Future<void> _onLoadClassAttendance(
    LoadClassAttendance event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(const AttendanceLoading());

    try {
      final records =
          await _repository.getClassAttendance(event.classId, event.date);
      final summary =
          await _repository.getClassSummary(event.classId, event.date);
      final pendingCount = await _repository.getPendingSyncCount();

      emit(AttendanceLoaded(
        records: records,
        summary: summary,
        selectedDate: event.date,
        classId: event.classId,
        pendingSyncCount: pendingCount,
        isOffline: !ConnectivityService.isOnline,
      ));
    } catch (e) {
      emit(AttendanceError('Failed to load class attendance: $e'));
    }
  }

  Future<void> _onMarkAttendance(
    MarkAttendance event,
    Emitter<AttendanceState> emit,
  ) async {
    final currentState = state;
    if (currentState is! AttendanceLoaded) return;

    emit(AttendanceMarking(currentState));

    try {
      final marked = await _repository.markAttendance(event.attendance);

      // Update records list
      final updatedRecords = [...currentState.records];
      final existingIndex = updatedRecords.indexWhere((r) => r.id == marked.id);
      if (existingIndex >= 0) {
        updatedRecords[existingIndex] = marked;
      } else {
        updatedRecords.add(marked);
      }

      final pendingCount = await _repository.getPendingSyncCount();

      emit(AttendanceMarked(
        updatedState: currentState.copyWith(
          records: updatedRecords,
          pendingSyncCount: pendingCount,
        ),
        message: 'Attendance marked successfully',
      ));

      // Emit loaded state after showing success
      emit(currentState.copyWith(
        records: updatedRecords,
        pendingSyncCount: pendingCount,
      ));
    } catch (e) {
      emit(AttendanceError('Failed to mark attendance: $e',
          previousState: currentState));
    }
  }

  Future<void> _onBatchMarkAttendance(
    BatchMarkAttendance event,
    Emitter<AttendanceState> emit,
  ) async {
    final currentState = state;
    if (currentState is! AttendanceLoaded) return;

    emit(AttendanceMarking(currentState));

    try {
      final marked =
          await _repository.batchMarkAttendance(event.attendanceRecords);

      // Update records list
      final updatedRecords = [...currentState.records];
      for (final record in marked) {
        final existingIndex =
            updatedRecords.indexWhere((r) => r.id == record.id);
        if (existingIndex >= 0) {
          updatedRecords[existingIndex] = record;
        } else {
          updatedRecords.add(record);
        }
      }

      final pendingCount = await _repository.getPendingSyncCount();

      emit(AttendanceMarked(
        updatedState: currentState.copyWith(
          records: updatedRecords,
          pendingSyncCount: pendingCount,
        ),
        message: 'Attendance marked for ${marked.length} students',
      ));

      emit(currentState.copyWith(
        records: updatedRecords,
        pendingSyncCount: pendingCount,
      ));
    } catch (e) {
      emit(AttendanceError('Failed to batch mark attendance: $e',
          previousState: currentState));
    }
  }

  Future<void> _onUpdateAttendance(
    UpdateAttendance event,
    Emitter<AttendanceState> emit,
  ) async {
    // Same as mark attendance
    add(MarkAttendance(event.attendance));
  }

  Future<void> _onDeleteAttendance(
    DeleteAttendance event,
    Emitter<AttendanceState> emit,
  ) async {
    final currentState = state;
    if (currentState is! AttendanceLoaded) return;

    try {
      await _repository.deleteAttendance(event.id);

      final updatedRecords =
          currentState.records.where((r) => r.id != event.id).toList();
      emit(currentState.copyWith(records: updatedRecords));
    } catch (e) {
      emit(AttendanceError('Failed to delete attendance: $e',
          previousState: currentState));
    }
  }

  Future<void> _onChangeSelectedDate(
    ChangeSelectedDate event,
    Emitter<AttendanceState> emit,
  ) async {
    final currentState = state;
    if (currentState is! AttendanceLoaded) return;

    if (currentState.classId != null) {
      add(LoadClassAttendance(
        classId: currentState.classId!,
        date: event.date,
      ));
    } else {
      emit(currentState.copyWith(selectedDate: event.date));
    }
  }

  Future<void> _onSyncAttendance(
    SyncAttendance event,
    Emitter<AttendanceState> emit,
  ) async {
    final currentState = state;
    if (currentState is! AttendanceLoaded) return;

    emit(AttendanceSyncing(currentState));

    try {
      await _repository.syncPendingRecords();
      final pendingCount = await _repository.getPendingSyncCount();

      emit(currentState.copyWith(
        pendingSyncCount: pendingCount,
        isOffline: false,
        isSyncing: false,
      ));
    } catch (e) {
      emit(currentState.copyWith(isSyncing: false));
    }
  }

  Future<void> _onLoadAttendanceSummary(
    LoadAttendanceSummary event,
    Emitter<AttendanceState> emit,
  ) async {
    final currentState = state;
    if (currentState is! AttendanceLoaded) return;

    try {
      AttendanceSummary? summary;
      if (event.studentId != null) {
        summary = await _repository.getStudentSummary(event.studentId!);
      } else if (event.classId != null) {
        summary = await _repository.getClassSummary(
            event.classId!, currentState.selectedDate);
      }

      emit(currentState.copyWith(summary: summary));
    } catch (e) {
      // Silently fail
    }
  }

  void _onFilterByStatus(
    FilterByStatus event,
    Emitter<AttendanceState> emit,
  ) {
    final currentState = state;
    if (currentState is! AttendanceLoaded) return;

    emit(currentState.copyWith(
      statusFilter: event.status,
      clearStatusFilter: event.status == null,
    ));
  }

  @override
  Future<void> close() {
    _connectivitySubscription?.cancel();
    return super.close();
  }
}
