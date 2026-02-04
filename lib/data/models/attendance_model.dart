import 'package:equatable/equatable.dart';

/// Attendance status enum
enum AttendanceStatus {
  present,
  absent,
  late,
  excused;

  static AttendanceStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'present':
        return AttendanceStatus.present;
      case 'absent':
        return AttendanceStatus.absent;
      case 'late':
        return AttendanceStatus.late;
      case 'excused':
        return AttendanceStatus.excused;
      default:
        return AttendanceStatus.absent;
    }
  }
}

/// Attendance record model
class AttendanceModel extends Equatable {
  final String id;
  final String studentId;
  final String classId;
  final DateTime date;
  final String status; // present, absent, late, excused
  final String? remarks;
  final String recordedBy; // User ID of teacher who recorded it
  final DateTime createdAt;
  final DateTime? updatedAt;

  // For offline sync
  final bool isSynced;
  final bool isPendingSync;
  final DateTime? localCreatedAt;
  final DateTime? syncedAt;

  const AttendanceModel({
    required this.id,
    required this.studentId,
    required this.classId,
    required this.date,
    required this.status,
    this.remarks,
    required this.recordedBy,
    required this.createdAt,
    this.updatedAt,
    this.isSynced = true,
    this.isPendingSync = false,
    this.localCreatedAt,
    this.syncedAt,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      id: json['id'] as String,
      studentId: json['student_id'] as String,
      classId: json['class_id'] as String,
      date: DateTime.parse(json['date'] as String),
      status: json['status'] as String,
      remarks: json['remarks'] as String?,
      recordedBy: json['recorded_by'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      isSynced: json['is_synced'] as bool? ?? true,
      isPendingSync: json['is_pending_sync'] as bool? ?? false,
      localCreatedAt: json['local_created_at'] != null
          ? DateTime.parse(json['local_created_at'] as String)
          : null,
      syncedAt: json['synced_at'] != null
          ? DateTime.parse(json['synced_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_id': studentId,
      'class_id': classId,
      'date': date.toIso8601String(),
      'status': status,
      'remarks': remarks,
      'recorded_by': recordedBy,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'is_synced': isSynced,
      'is_pending_sync': isPendingSync,
      'local_created_at': localCreatedAt?.toIso8601String(),
      'synced_at': syncedAt?.toIso8601String(),
    };
  }

  /// Convert to Supabase-compatible JSON (excludes local-only fields)
  Map<String, dynamic> toSupabaseJson() {
    return {
      'id': id,
      'student_id': studentId,
      'class_id': classId,
      'date': date.toIso8601String().split('T')[0],
      'status': status,
      'remarks': remarks,
      'recorded_by': recordedBy,
    };
  }

  /// Create a copy with modified fields
  AttendanceModel copyWith({
    String? id,
    String? studentId,
    String? classId,
    DateTime? date,
    String? status,
    String? remarks,
    String? recordedBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isSynced,
    bool? isPendingSync,
    DateTime? localCreatedAt,
    DateTime? syncedAt,
  }) {
    return AttendanceModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      classId: classId ?? this.classId,
      date: date ?? this.date,
      status: status ?? this.status,
      remarks: remarks ?? this.remarks,
      recordedBy: recordedBy ?? this.recordedBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
      isPendingSync: isPendingSync ?? this.isPendingSync,
      localCreatedAt: localCreatedAt ?? this.localCreatedAt,
      syncedAt: syncedAt ?? this.syncedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        studentId,
        classId,
        date,
        status,
        remarks,
        recordedBy,
        createdAt,
        updatedAt,
        isSynced,
        isPendingSync,
        localCreatedAt,
        syncedAt,
      ];
}

/// Attendance summary model for statistics
class AttendanceSummary extends Equatable {
  final int total;
  final int present;
  final int absent;
  final int late;
  final int excused;
  final double attendanceRate;

  const AttendanceSummary({
    required this.total,
    required this.present,
    required this.absent,
    required this.late,
    required this.excused,
    required this.attendanceRate,
  });

  factory AttendanceSummary.empty() {
    return const AttendanceSummary(
      total: 0,
      present: 0,
      absent: 0,
      late: 0,
      excused: 0,
      attendanceRate: 0.0,
    );
  }

  factory AttendanceSummary.fromRecords(List<AttendanceModel> records) {
    if (records.isEmpty) return AttendanceSummary.empty();

    int present = 0;
    int absent = 0;
    int late = 0;
    int excused = 0;

    for (final record in records) {
      switch (record.status.toLowerCase()) {
        case 'present':
          present++;
          break;
        case 'absent':
          absent++;
          break;
        case 'late':
          late++;
          break;
        case 'excused':
          excused++;
          break;
      }
    }

    final total = records.length;
    final attendanceRate = total > 0 ? ((present + late) / total) * 100 : 0.0;

    return AttendanceSummary(
      total: total,
      present: present,
      absent: absent,
      late: late,
      excused: excused,
      attendanceRate: attendanceRate,
    );
  }

  @override
  List<Object?> get props =>
      [total, present, absent, late, excused, attendanceRate];
}
