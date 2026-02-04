import 'package:equatable/equatable.dart';
import '../../../data/models/attendance_model.dart';

/// States for AttendanceBloc
abstract class AttendanceState extends Equatable {
  const AttendanceState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class AttendanceInitial extends AttendanceState {
  const AttendanceInitial();
}

/// Loading state
class AttendanceLoading extends AttendanceState {
  const AttendanceLoading();
}

/// Loaded state with attendance records
class AttendanceLoaded extends AttendanceState {
  final List<AttendanceModel> records;
  final AttendanceSummary? summary;
  final DateTime selectedDate;
  final String? studentId;
  final String? classId;
  final AttendanceStatus? statusFilter;
  final int pendingSyncCount;
  final bool isOffline;
  final bool isSyncing;

  const AttendanceLoaded({
    required this.records,
    this.summary,
    required this.selectedDate,
    this.studentId,
    this.classId,
    this.statusFilter,
    this.pendingSyncCount = 0,
    this.isOffline = false,
    this.isSyncing = false,
  });

  /// Get records filtered by current status filter
  List<AttendanceModel> get filteredRecords {
    if (statusFilter == null) return records;
    return records
        .where((r) => r.status.toLowerCase() == statusFilter!.name)
        .toList();
  }

  /// Get present count
  int get presentCount =>
      records.where((r) => r.status.toLowerCase() == 'present').length;

  /// Get absent count
  int get absentCount =>
      records.where((r) => r.status.toLowerCase() == 'absent').length;

  /// Get late count
  int get lateCount =>
      records.where((r) => r.status.toLowerCase() == 'late').length;

  /// Get excused count
  int get excusedCount =>
      records.where((r) => r.status.toLowerCase() == 'excused').length;

  /// Get attendance percentage
  double get attendancePercentage {
    if (records.isEmpty) return 0;
    final presentAndLate = presentCount + lateCount;
    return (presentAndLate / records.length) * 100;
  }

  AttendanceLoaded copyWith({
    List<AttendanceModel>? records,
    AttendanceSummary? summary,
    DateTime? selectedDate,
    String? studentId,
    String? classId,
    AttendanceStatus? statusFilter,
    int? pendingSyncCount,
    bool? isOffline,
    bool? isSyncing,
    bool clearStudentId = false,
    bool clearClassId = false,
    bool clearStatusFilter = false,
  }) {
    return AttendanceLoaded(
      records: records ?? this.records,
      summary: summary ?? this.summary,
      selectedDate: selectedDate ?? this.selectedDate,
      studentId: clearStudentId ? null : (studentId ?? this.studentId),
      classId: clearClassId ? null : (classId ?? this.classId),
      statusFilter:
          clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      pendingSyncCount: pendingSyncCount ?? this.pendingSyncCount,
      isOffline: isOffline ?? this.isOffline,
      isSyncing: isSyncing ?? this.isSyncing,
    );
  }

  @override
  List<Object?> get props => [
        records,
        summary,
        selectedDate,
        studentId,
        classId,
        statusFilter,
        pendingSyncCount,
        isOffline,
        isSyncing,
      ];
}

/// Marking attendance state
class AttendanceMarking extends AttendanceState {
  final AttendanceLoaded previousState;

  const AttendanceMarking(this.previousState);

  @override
  List<Object?> get props => [previousState];
}

/// Attendance marked successfully
class AttendanceMarked extends AttendanceState {
  final AttendanceLoaded updatedState;
  final String message;

  const AttendanceMarked({
    required this.updatedState,
    required this.message,
  });

  @override
  List<Object?> get props => [updatedState, message];
}

/// Syncing state
class AttendanceSyncing extends AttendanceState {
  final AttendanceLoaded previousState;

  const AttendanceSyncing(this.previousState);

  @override
  List<Object?> get props => [previousState];
}

/// Error state
class AttendanceError extends AttendanceState {
  final String message;
  final AttendanceLoaded? previousState;

  const AttendanceError(this.message, {this.previousState});

  @override
  List<Object?> get props => [message, previousState];
}
