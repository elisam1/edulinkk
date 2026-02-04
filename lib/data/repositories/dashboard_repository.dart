import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/student_model.dart';
import '../models/class_model.dart';

/// Repository for dashboard-related data operations
class DashboardRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Get students for a specific class
  Future<List<StudentModel>> getStudentsByClass(String classId) async {
    try {
      final response = await _supabase
          .from('students')
          .select()
          .eq('class_id', classId)
          .eq('is_active', true)
          .order('full_name');

      return (response as List)
          .map((json) => StudentModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch students: $e');
    }
  }

  /// Get classes for a teacher
  Future<List<ClassModel>> getTeacherClasses(String teacherId) async {
    try {
      final response = await _supabase
          .from('classes')
          .select()
          .eq('teacher_id', teacherId)
          .order('name');

      return (response as List)
          .map((json) => ClassModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch teacher classes: $e');
    }
  }

  /// Get children for a parent
  Future<List<Map<String, dynamic>>> getParentChildren(String parentId) async {
    try {
      final response = await _supabase.from('parent_student').select('''
            student_id,
            students (
              id,
              full_name,
              student_number,
              class_id,
              classes (
                name,
                school_id,
                schools (name)
              )
            )
          ''').eq('parent_id', parentId);

      return (response as List).map((item) {
        final student = item['students'];
        final classData = student['classes'];
        return {
          'id': student['id'],
          'name': student['full_name'],
          'studentNumber': student['student_number'],
          'class': classData['name'],
          'school': classData['schools']['name'],
        };
      }).toList();
    } catch (e) {
      throw Exception('Failed to fetch parent children: $e');
    }
  }

  /// Get attendance records for a class on a specific date
  Future<List<Map<String, dynamic>>> getClassAttendance(
      String classId, DateTime date) async {
    try {
      final dateStr = date.toIso8601String().split('T')[0];
      final response = await _supabase.from('attendance').select('''
            id,
            student_id,
            status,
            notes,
            students (full_name, student_number)
          ''').eq('class_id', classId).eq('date', dateStr);

      return (response as List).map((item) {
        return {
          'id': item['id'],
          'studentId': item['student_id'],
          'studentName': item['students']['full_name'],
          'rollNo': item['students']['student_number'],
          'status': item['status'],
          'notes': item['notes'],
        };
      }).toList();
    } catch (e) {
      throw Exception('Failed to fetch attendance: $e');
    }
  }

  /// Submit attendance for a class
  Future<void> submitAttendance({
    required String classId,
    required DateTime date,
    required Map<String, String> attendanceData,
    required String markedBy,
  }) async {
    try {
      final dateStr = date.toIso8601String().split('T')[0];

      final records = attendanceData.entries
          .map((entry) => {
                'class_id': classId,
                'student_id': entry.key,
                'date': dateStr,
                'status': entry.value,
                'marked_by': markedBy,
                'created_at': DateTime.now().toIso8601String(),
              })
          .toList();

      await _supabase.from('attendance').upsert(records);
    } catch (e) {
      throw Exception('Failed to submit attendance: $e');
    }
  }

  /// Get grade records for a student
  Future<List<Map<String, dynamic>>> getStudentGrades(
      String studentId, String termId) async {
    try {
      final response = await _supabase.from('grades').select('''
            id,
            subject,
            score,
            grade,
            comment,
            subjects (name, icon)
          ''').eq('student_id', studentId).eq('term_id', termId);

      return (response as List).cast<Map<String, dynamic>>();
    } catch (e) {
      throw Exception('Failed to fetch grades: $e');
    }
  }

  /// Get schedule for a class
  Future<List<Map<String, dynamic>>> getClassSchedule(String classId) async {
    try {
      final response = await _supabase.from('schedules').select('''
            id,
            day_of_week,
            start_time,
            end_time,
            subject,
            teacher_id,
            room,
            teachers (full_name)
          ''').eq('class_id', classId).order('day_of_week').order('start_time');

      return (response as List).cast<Map<String, dynamic>>();
    } catch (e) {
      throw Exception('Failed to fetch schedule: $e');
    }
  }

  /// Get dashboard stats for a user
  Future<Map<String, dynamic>> getDashboardStats(
      String userId, String role) async {
    try {
      switch (role) {
        case 'teacher':
          return await _getTeacherStats(userId);
        case 'student':
          return await _getStudentStats(userId);
        case 'parent':
          return await _getParentStats(userId);
        case 'school_admin':
          return await _getSchoolAdminStats(userId);
        default:
          return {};
      }
    } catch (e) {
      throw Exception('Failed to fetch dashboard stats: $e');
    }
  }

  Future<Map<String, dynamic>> _getTeacherStats(String teacherId) async {
    final classesResponse = await _supabase
        .from('classes')
        .select('id')
        .eq('teacher_id', teacherId);

    final classIds = (classesResponse as List).map((c) => c['id']).toList();

    int totalStudents = 0;
    if (classIds.isNotEmpty) {
      final studentsResponse = await _supabase
          .from('students')
          .select('id')
          .inFilter('class_id', classIds);
      totalStudents = (studentsResponse as List).length;
    }

    return {
      'totalClasses': classIds.length,
      'totalStudents': totalStudents,
    };
  }

  Future<Map<String, dynamic>> _getStudentStats(String studentId) async {
    // Get student's courses count
    final coursesResponse = await _supabase
        .from('course_enrollments')
        .select('id')
        .eq('student_id', studentId);

    // Get attendance percentage
    final attendanceResponse = await _supabase
        .from('attendance')
        .select('status')
        .eq('student_id', studentId);

    final totalAttendance = (attendanceResponse as List).length;
    final presentCount = (attendanceResponse as List)
        .where((a) => a['status'] == 'present')
        .length;
    final attendancePercentage = totalAttendance > 0
        ? (presentCount / totalAttendance * 100).round()
        : 0;

    return {
      'totalCourses': (coursesResponse as List).length,
      'attendancePercentage': attendancePercentage,
    };
  }

  Future<Map<String, dynamic>> _getParentStats(String parentId) async {
    final childrenResponse = await _supabase
        .from('parent_student')
        .select('student_id')
        .eq('parent_id', parentId);

    return {
      'totalChildren': (childrenResponse as List).length,
    };
  }

  Future<Map<String, dynamic>> _getSchoolAdminStats(String adminId) async {
    // Get admin's school
    final userResponse = await _supabase
        .from('users')
        .select('school_id')
        .eq('id', adminId)
        .single();

    final schoolId = userResponse['school_id'];

    // Get teachers count
    final teachersResponse = await _supabase
        .from('users')
        .select('id')
        .eq('school_id', schoolId)
        .eq('role', 'teacher');

    // Get students count
    final studentsResponse =
        await _supabase.from('students').select('id').eq('school_id', schoolId);

    return {
      'totalTeachers': (teachersResponse as List).length,
      'totalStudents': (studentsResponse as List).length,
      'schoolId': schoolId,
    };
  }

  /// Search across entities
  Future<List<Map<String, dynamic>>> search(
      String query, String schoolId) async {
    try {
      final results = <Map<String, dynamic>>[];

      // Search students
      final studentsResponse = await _supabase
          .from('students')
          .select('id, full_name, student_number, classes(name)')
          .eq('school_id', schoolId)
          .ilike('full_name', '%$query%')
          .limit(10);

      for (final student in studentsResponse as List) {
        results.add({
          'type': 'student',
          'id': student['id'],
          'title': student['full_name'],
          'subtitle': student['classes']?['name'] ?? '',
        });
      }

      // Search teachers
      final teachersResponse = await _supabase
          .from('users')
          .select('id, full_name, subject')
          .eq('school_id', schoolId)
          .eq('role', 'teacher')
          .ilike('full_name', '%$query%')
          .limit(10);

      for (final teacher in teachersResponse as List) {
        results.add({
          'type': 'teacher',
          'id': teacher['id'],
          'title': teacher['full_name'],
          'subtitle': teacher['subject'] ?? '',
        });
      }

      // Search classes
      final classesResponse = await _supabase
          .from('classes')
          .select('id, name, grade_level')
          .eq('school_id', schoolId)
          .ilike('name', '%$query%')
          .limit(10);

      for (final classItem in classesResponse as List) {
        results.add({
          'type': 'class',
          'id': classItem['id'],
          'title': classItem['name'],
          'subtitle': 'Grade ${classItem['grade_level']}',
        });
      }

      return results;
    } catch (e) {
      throw Exception('Failed to search: $e');
    }
  }
}
