import 'package:equatable/equatable.dart';
import '../../../data/models/attendance_model.dart';

/// Events for AttendanceBloc
abstract class AttendanceEvent extends Equatable {
  const AttendanceEvent();

  @override
  List<Object?> get props => [];
}

/// Load student's attendance
class LoadStudentAttendance extends AttendanceEvent {
  final String studentId;

  const LoadStudentAttendance(this.studentId);

  @override
  List<Object?> get props => [studentId];
}

/// Load student's attendance by date range
class LoadStudentAttendanceByDateRange extends AttendanceEvent {
  final String studentId;
  final DateTime startDate;
  final DateTime endDate;

  const LoadStudentAttendanceByDateRange({
    required this.studentId,
    required this.startDate,
    required this.endDate,
  });

  @override
  List<Object?> get props => [studentId, startDate, endDate];
}

/// Load class attendance for a specific date
class LoadClassAttendance extends AttendanceEvent {
  final String classId;
  final DateTime date;

  const LoadClassAttendance({
    required this.classId,
    required this.date,
  });

  @override
  List<Object?> get props => [classId, date];
}

/// Mark attendance for a student
class MarkAttendance extends AttendanceEvent {
  final AttendanceModel attendance;

  const MarkAttendance(this.attendance);

  @override
  List<Object?> get props => [attendance];
}

/// Batch mark attendance for multiple students
class BatchMarkAttendance extends AttendanceEvent {
  final List<AttendanceModel> attendanceRecords;

  const BatchMarkAttendance(this.attendanceRecords);

  @override
  List<Object?> get props => [attendanceRecords];
}

/// Update existing attendance record
class UpdateAttendance extends AttendanceEvent {
  final AttendanceModel attendance;

  const UpdateAttendance(this.attendance);

  @override
  List<Object?> get props => [attendance];
}

/// Delete attendance record
class DeleteAttendance extends AttendanceEvent {
  final String id;

  const DeleteAttendance(this.id);

  @override
  List<Object?> get props => [id];
}

/// Change selected date
class ChangeSelectedDate extends AttendanceEvent {
  final DateTime date;

  const ChangeSelectedDate(this.date);

  @override
  List<Object?> get props => [date];
}

/// Sync pending attendance records
class SyncAttendance extends AttendanceEvent {
  const SyncAttendance();
}

/// Load attendance summary
class LoadAttendanceSummary extends AttendanceEvent {
  final String? studentId;
  final String? classId;

  const LoadAttendanceSummary({this.studentId, this.classId});

  @override
  List<Object?> get props => [studentId, classId];
}

/// Filter by status
class FilterByStatus extends AttendanceEvent {
  final AttendanceStatus? status;

  const FilterByStatus(this.status);

  @override
  List<Object?> get props => [status];
}
