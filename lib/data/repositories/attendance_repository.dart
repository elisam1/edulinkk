import 'dart:async';
import '../datasources/local/attendance_local_datasource.dart';
import '../datasources/remote/attendance_remote_datasource.dart';
import '../models/attendance_model.dart';
import '../../core/services/connectivity_service.dart';

/// Repository for attendance records with offline-first support
class AttendanceRepository {
  final AttendanceLocalDatasource _localDatasource;
  final AttendanceRemoteDatasource _remoteDatasource;

  AttendanceRepository({
    required AttendanceLocalDatasource localDatasource,
    required AttendanceRemoteDatasource remoteDatasource,
  })  : _localDatasource = localDatasource,
        _remoteDatasource = remoteDatasource;

  /// Get student attendance with offline-first approach
  Future<List<AttendanceModel>> getStudentAttendance(String studentId) async {
    // Return local immediately
    final localRecords = await _localDatasource.getStudentAttendance(studentId);
    if (localRecords.isNotEmpty) {
      _syncStudentAttendanceInBackground(studentId);
      return localRecords;
    }

    // If online, fetch from remote
    if (ConnectivityService.isOnline) {
      try {
        final remoteRecords =
            await _remoteDatasource.getStudentAttendance(studentId);
        for (final record in remoteRecords) {
          await _localDatasource.saveAttendance(record);
        }
        return remoteRecords;
      } catch (e) {
        return localRecords;
      }
    }

    return localRecords;
  }

  /// Sync student attendance in background
  Future<void> _syncStudentAttendanceInBackground(String studentId) async {
    if (!ConnectivityService.isOnline) return;

    try {
      final remoteRecords =
          await _remoteDatasource.getStudentAttendance(studentId);
      for (final record in remoteRecords) {
        await _localDatasource.saveAttendance(record);
      }
    } catch (e) {
      // Silently fail
    }
  }

  /// Get student attendance by date range
  Future<List<AttendanceModel>> getStudentAttendanceByDateRange(
    String studentId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final localRecords = await _localDatasource.getStudentAttendanceByDateRange(
      studentId,
      startDate,
      endDate,
    );

    if (localRecords.isNotEmpty) return localRecords;

    if (ConnectivityService.isOnline) {
      try {
        final remoteRecords =
            await _remoteDatasource.getStudentAttendanceByDateRange(
          studentId,
          startDate,
          endDate,
        );
        for (final record in remoteRecords) {
          await _localDatasource.saveAttendance(record);
        }
        return remoteRecords;
      } catch (e) {
        return localRecords;
      }
    }

    return localRecords;
  }

  /// Get class attendance for a specific date
  Future<List<AttendanceModel>> getClassAttendance(
      String classId, DateTime date) async {
    final localRecords =
        await _localDatasource.getClassAttendance(classId, date);
    if (localRecords.isNotEmpty) return localRecords;

    if (ConnectivityService.isOnline) {
      try {
        final remoteRecords =
            await _remoteDatasource.getClassAttendance(classId, date);
        for (final record in remoteRecords) {
          await _localDatasource.saveAttendance(record);
        }
        return remoteRecords;
      } catch (e) {
        return localRecords;
      }
    }

    return localRecords;
  }

  /// Get attendance summary for a student
  Future<AttendanceSummary> getStudentSummary(String studentId) async {
    final records = await getStudentAttendance(studentId);
    return _localDatasource.calculateSummary(records);
  }

  /// Get attendance summary for a class
  Future<AttendanceSummary> getClassSummary(
      String classId, DateTime date) async {
    final records = await getClassAttendance(classId, date);
    return _localDatasource.calculateSummary(records);
  }

  /// Mark attendance (offline-first)
  Future<AttendanceModel> markAttendance(AttendanceModel attendance) async {
    // Always save locally first
    await _localDatasource.saveAttendance(attendance);

    // Try to sync immediately if online
    if (ConnectivityService.isOnline) {
      try {
        final synced = await _remoteDatasource.upsertAttendance(attendance);
        await _localDatasource.markAsSynced(attendance.id);
        return synced;
      } catch (e) {
        // Mark for later sync
        await _localDatasource.addToPendingSync(attendance);
        return attendance;
      }
    } else {
      // Mark for later sync
      await _localDatasource.addToPendingSync(attendance);
      return attendance;
    }
  }

  /// Batch mark attendance (offline-first)
  Future<List<AttendanceModel>> batchMarkAttendance(
      List<AttendanceModel> records) async {
    // Save all locally first
    for (final record in records) {
      await _localDatasource.saveAttendance(record);
    }

    if (ConnectivityService.isOnline) {
      try {
        final synced = await _remoteDatasource.batchUpsertAttendance(records);
        for (final record in synced) {
          await _localDatasource.markAsSynced(record.id);
        }
        return synced;
      } catch (e) {
        // Mark all for later sync
        for (final record in records) {
          await _localDatasource.addToPendingSync(record);
        }
        return records;
      }
    } else {
      for (final record in records) {
        await _localDatasource.addToPendingSync(record);
      }
      return records;
    }
  }

  /// Sync pending attendance records
  Future<int> syncPendingRecords() async {
    if (!ConnectivityService.isOnline) return 0;

    final pending = await _localDatasource.getPendingSyncRecords();
    if (pending.isEmpty) return 0;

    int synced = 0;
    for (final record in pending) {
      try {
        await _remoteDatasource.upsertAttendance(record);
        await _localDatasource.markAsSynced(record.id);
        synced++;
      } catch (e) {
        // Continue with next record
      }
    }

    return synced;
  }

  /// Get pending sync count
  Future<int> getPendingSyncCount() async {
    final pending = await _localDatasource.getPendingSyncRecords();
    return pending.length;
  }

  /// Check if attendance is already marked
  Future<bool> isAttendanceMarked(String studentId, DateTime date) async {
    final localMarked =
        await _localDatasource.isAttendanceMarked(studentId, date);
    if (localMarked) return true;

    if (ConnectivityService.isOnline) {
      try {
        return _remoteDatasource.isAttendanceMarked(studentId, date);
      } catch (e) {
        return localMarked;
      }
    }

    return localMarked;
  }

  /// Force sync from server
  Future<void> syncFromServer(String classId, DateTime date) async {
    if (!ConnectivityService.isOnline) return;

    try {
      final remoteRecords =
          await _remoteDatasource.getClassAttendance(classId, date);
      for (final record in remoteRecords) {
        await _localDatasource.saveAttendance(record);
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Delete attendance record
  Future<void> deleteAttendance(String id) async {
    await _localDatasource.deleteAttendance(id);

    if (ConnectivityService.isOnline) {
      try {
        await _remoteDatasource.deleteAttendance(id);
      } catch (e) {
        // Mark for later deletion
      }
    }
  }

  /// Clear local cache
  Future<void> clearCache() async {
    await _localDatasource.clearAllAttendance();
  }
}
