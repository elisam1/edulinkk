import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/attendance_model.dart';

/// Remote datasource for attendance records using Supabase
class AttendanceRemoteDatasource {
  final SupabaseClient _client;

  AttendanceRemoteDatasource(this._client);

  /// Get attendance records for a student
  Future<List<AttendanceModel>> getStudentAttendance(String studentId) async {
    final response = await _client
        .from('attendance')
        .select()
        .eq('student_id', studentId)
        .order('date', ascending: false);

    return (response as List)
        .map((json) => AttendanceModel.fromJson(json))
        .toList();
  }

  /// Get attendance for a student within a date range
  Future<List<AttendanceModel>> getStudentAttendanceByDateRange(
    String studentId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final response = await _client
        .from('attendance')
        .select()
        .eq('student_id', studentId)
        .gte('date', startDate.toIso8601String().split('T')[0])
        .lte('date', endDate.toIso8601String().split('T')[0])
        .order('date', ascending: false);

    return (response as List)
        .map((json) => AttendanceModel.fromJson(json))
        .toList();
  }

  /// Get attendance for a class on a specific date
  Future<List<AttendanceModel>> getClassAttendance(
      String classId, DateTime date) async {
    final dateStr = date.toIso8601String().split('T')[0];
    final response = await _client
        .from('attendance')
        .select()
        .eq('class_id', classId)
        .eq('date', dateStr)
        .order('created_at', ascending: true);

    return (response as List)
        .map((json) => AttendanceModel.fromJson(json))
        .toList();
  }

  /// Get attendance for a class within a date range
  Future<List<AttendanceModel>> getClassAttendanceByDateRange(
    String classId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final response = await _client
        .from('attendance')
        .select()
        .eq('class_id', classId)
        .gte('date', startDate.toIso8601String().split('T')[0])
        .lte('date', endDate.toIso8601String().split('T')[0])
        .order('date', ascending: false);

    return (response as List)
        .map((json) => AttendanceModel.fromJson(json))
        .toList();
  }

  /// Get a specific attendance record
  Future<AttendanceModel?> getAttendance(String id) async {
    final response =
        await _client.from('attendance').select().eq('id', id).maybeSingle();

    if (response == null) return null;
    return AttendanceModel.fromJson(response);
  }

  /// Create attendance record
  Future<AttendanceModel> createAttendance(AttendanceModel attendance) async {
    final response = await _client
        .from('attendance')
        .insert(attendance.toSupabaseJson())
        .select()
        .single();

    return AttendanceModel.fromJson(response);
  }

  /// Update attendance record
  Future<AttendanceModel> updateAttendance(AttendanceModel attendance) async {
    final response = await _client
        .from('attendance')
        .update(attendance.toSupabaseJson())
        .eq('id', attendance.id)
        .select()
        .single();

    return AttendanceModel.fromJson(response);
  }

  /// Upsert attendance record (for offline sync)
  Future<AttendanceModel> upsertAttendance(AttendanceModel attendance) async {
    final response = await _client
        .from('attendance')
        .upsert(attendance.toSupabaseJson())
        .select()
        .single();

    return AttendanceModel.fromJson(response);
  }

  /// Batch upsert attendance records
  Future<List<AttendanceModel>> batchUpsertAttendance(
      List<AttendanceModel> records) async {
    final data = records.map((r) => r.toSupabaseJson()).toList();
    final response = await _client.from('attendance').upsert(data).select();

    return (response as List)
        .map((json) => AttendanceModel.fromJson(json))
        .toList();
  }

  /// Delete attendance record
  Future<void> deleteAttendance(String id) async {
    await _client.from('attendance').delete().eq('id', id);
  }

  /// Get attendance updated after a certain time (for sync)
  Future<List<AttendanceModel>> getAttendanceUpdatedAfter(DateTime time) async {
    final response = await _client
        .from('attendance')
        .select()
        .gt('updated_at', time.toIso8601String())
        .order('updated_at', ascending: true);

    return (response as List)
        .map((json) => AttendanceModel.fromJson(json))
        .toList();
  }

  /// Get today's attendance summary for a school
  Future<Map<String, int>> getTodaySchoolSummary(String schoolId) async {
    final today = DateTime.now().toIso8601String().split('T')[0];

    final response = await _client
        .from('attendance')
        .select('status')
        .eq('date', today)
        .eq('students.school_id', schoolId);

    final records = response as List;
    return {
      'present': records.where((r) => r['status'] == 'present').length,
      'absent': records.where((r) => r['status'] == 'absent').length,
      'late': records.where((r) => r['status'] == 'late').length,
      'excused': records.where((r) => r['status'] == 'excused').length,
      'total': records.length,
    };
  }

  /// Check if attendance is already marked for a student on a date
  Future<bool> isAttendanceMarked(String studentId, DateTime date) async {
    final dateStr = date.toIso8601String().split('T')[0];
    final response = await _client
        .from('attendance')
        .select('id')
        .eq('student_id', studentId)
        .eq('date', dateStr)
        .maybeSingle();

    return response != null;
  }
}
