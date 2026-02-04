import 'package:hive_flutter/hive_flutter.dart';
import '../../models/attendance_model.dart';

/// Local datasource for attendance records using Hive
class AttendanceLocalDatasource {
  static const String _boxName = 'attendance_records';
  static const String _pendingSyncBoxName = 'attendance_pending_sync';

  Box<Map>? _attendanceBox;
  Box<Map>? _pendingSyncBox;

  Future<void> init() async {
    _attendanceBox = await Hive.openBox<Map>(_boxName);
    _pendingSyncBox = await Hive.openBox<Map>(_pendingSyncBoxName);
  }

  Box<Map> get _attendance {
    if (_attendanceBox == null || !_attendanceBox!.isOpen) {
      throw Exception('Attendance box not initialized. Call init() first.');
    }
    return _attendanceBox!;
  }

  Box<Map> get _pendingSync {
    if (_pendingSyncBox == null || !_pendingSyncBox!.isOpen) {
      throw Exception('Pending sync box not initialized. Call init() first.');
    }
    return _pendingSyncBox!;
  }

  /// Get all cached attendance records
  Future<List<AttendanceModel>> getAllRecords() async {
    final records = _attendance.values.map((data) {
      return AttendanceModel.fromJson(Map<String, dynamic>.from(data));
    }).toList();
    return records;
  }

  /// Get attendance records for a student
  Future<List<AttendanceModel>> getStudentAttendance(String studentId) async {
    final allRecords = await getAllRecords();
    return allRecords.where((r) => r.studentId == studentId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Get attendance records for a class on a specific date
  Future<List<AttendanceModel>> getClassAttendance(
      String classId, DateTime date) async {
    final allRecords = await getAllRecords();
    final dateStr = date.toIso8601String().split('T')[0];
    return allRecords
        .where((r) =>
            r.classId == classId &&
            r.date.toIso8601String().split('T')[0] == dateStr)
        .toList();
  }

  /// Get attendance records for a date range
  Future<List<AttendanceModel>> getAttendanceByDateRange(
    String studentId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final allRecords = await getAllRecords();
    return allRecords
        .where((r) =>
            r.studentId == studentId &&
            r.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
            r.date.isBefore(endDate.add(const Duration(days: 1))))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Alias for getAttendanceByDateRange (for repository compatibility)
  Future<List<AttendanceModel>> getStudentAttendanceByDateRange(
    String studentId,
    DateTime startDate,
    DateTime endDate,
  ) =>
      getAttendanceByDateRange(studentId, startDate, endDate);

  /// Check if attendance is already marked for a student on a date
  Future<bool> isAttendanceMarked(String studentId, DateTime date) async {
    final dateStr = date.toIso8601String().split('T')[0];
    final allRecords = await getAllRecords();
    return allRecords.any((r) =>
        r.studentId == studentId &&
        r.date.toIso8601String().split('T')[0] == dateStr);
  }

  /// Get a specific attendance record
  Future<AttendanceModel?> getRecord(String id) async {
    final data = _attendance.get(id);
    if (data == null) return null;
    return AttendanceModel.fromJson(Map<String, dynamic>.from(data));
  }

  /// Save an attendance record
  Future<void> saveRecord(AttendanceModel record) async {
    await _attendance.put(record.id, record.toJson());
  }

  /// Alias for saveRecord (for repository compatibility)
  Future<void> saveAttendance(AttendanceModel record) => saveRecord(record);

  /// Save multiple attendance records
  Future<void> saveRecords(List<AttendanceModel> records) async {
    final entries = {for (var record in records) record.id: record.toJson()};
    await _attendance.putAll(entries);
  }

  /// Delete an attendance record
  Future<void> deleteRecord(String id) async {
    await _attendance.delete(id);
    await _pendingSync.delete(id);
  }

  /// Alias for deleteRecord (for repository compatibility)
  Future<void> deleteAttendance(String id) => deleteRecord(id);

  /// Clear all attendance records
  Future<void> clearAllRecords() async {
    await _attendance.clear();
    await _pendingSync.clear();
  }

  /// Alias for clearAllRecords (for repository compatibility)
  Future<void> clearAllAttendance() => clearAllRecords();

  /// Add record to pending sync queue
  Future<void> addToPendingSync(AttendanceModel record) async {
    final updated = record.copyWith(isPendingSync: true, isSynced: false);
    await saveRecord(updated);
    await _pendingSync.put(record.id, updated.toJson());
  }

  /// Get all pending sync records
  Future<List<AttendanceModel>> getPendingSyncRecords() async {
    final records = _pendingSync.values.map((data) {
      return AttendanceModel.fromJson(Map<String, dynamic>.from(data));
    }).toList();
    return records;
  }

  /// Mark record as synced
  Future<void> markAsSynced(String id) async {
    final record = await getRecord(id);
    if (record != null) {
      final updated = record.copyWith(
        isSynced: true,
        isPendingSync: false,
        syncedAt: DateTime.now(),
      );
      await saveRecord(updated);
      await _pendingSync.delete(id);
    }
  }

  /// Get attendance summary for a student
  Future<AttendanceSummary> getStudentSummary(String studentId) async {
    final records = await getStudentAttendance(studentId);
    return AttendanceSummary.fromRecords(records);
  }

  /// Calculate summary from records
  AttendanceSummary calculateSummary(List<AttendanceModel> records) {
    return AttendanceSummary.fromRecords(records);
  }

  /// Get last sync time
  Future<DateTime?> getLastSyncTime() async {
    final syncBox = await Hive.openBox('sync_metadata');
    final timestamp = syncBox.get('attendance_last_sync');
    if (timestamp != null) {
      return DateTime.parse(timestamp as String);
    }
    return null;
  }

  /// Set last sync time
  Future<void> setLastSyncTime(DateTime time) async {
    final syncBox = await Hive.openBox('sync_metadata');
    await syncBox.put('attendance_last_sync', time.toIso8601String());
  }

  /// Get count of pending sync items
  Future<int> getPendingSyncCount() async {
    return _pendingSync.length;
  }
}
