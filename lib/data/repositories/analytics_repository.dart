import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/analytics_model.dart';

class AnalyticsRepository {
  final SupabaseClient _supabase;

  AnalyticsRepository({SupabaseClient? supabaseClient})
      : _supabase = supabaseClient ?? Supabase.instance.client;

  /// Get student performance
  Future<StudentPerformanceModel> getStudentPerformance(
    String studentId, {
    String? term,
    String? academicYear,
  }) async {
    // Get student info
    final studentInfo = await _supabase
        .from('users')
        .select('name, class_name')
        .eq('id', studentId)
        .single();

    // Get grades
    final grades = await _supabase
        .from('grades')
        .select('subject_name, score')
        .eq('student_id', studentId);

    // Calculate subject scores
    Map<String, List<double>> subjectGrades = {};
    for (var grade in grades) {
      final subject = grade['subject_name'] as String;
      final score = (grade['score'] as num).toDouble();
      subjectGrades.putIfAbsent(subject, () => []).add(score);
    }

    Map<String, double> subjectScores = {};
    double totalScore = 0;
    int subjectCount = 0;
    for (var entry in subjectGrades.entries) {
      final avg = entry.value.reduce((a, b) => a + b) / entry.value.length;
      subjectScores[entry.key] = avg;
      totalScore += avg;
      subjectCount++;
    }

    final overallAverage = subjectCount > 0 ? totalScore / subjectCount : 0.0;

    // Get attendance rate
    final attendanceData = await _supabase
        .from('attendance')
        .select('status')
        .eq('student_id', studentId);

    final totalDays = attendanceData.length;
    final presentDays =
        attendanceData.where((a) => a['status'] == 'present').length;
    final attendanceRate =
        totalDays > 0 ? (presentDays / totalDays) * 100 : 100;

    // Get assignment stats
    final submissions = await _supabase
        .from('submissions')
        .select('id')
        .eq('student_id', studentId);

    final totalAssignments = await _supabase
        .from('assignments')
        .select('id')
        .eq('status', 'published');

    // Get rank
    final classmates = await _supabase
        .from('users')
        .select('id')
        .eq('role', 'student')
        .eq('class_name', studentInfo['class_name']);

    // Determine trend (simplified - compare with previous term)
    PerformanceTrend trend = PerformanceTrend.stable;
    final previousAverage = overallAverage * 0.95; // Mock previous average
    if (overallAverage > previousAverage + 5) {
      trend = PerformanceTrend.improving;
    } else if (overallAverage < previousAverage - 5) {
      trend = PerformanceTrend.declining;
    }

    return StudentPerformanceModel(
      studentId: studentId,
      studentName: studentInfo['name'] as String? ?? 'Unknown',
      className: studentInfo['class_name'] as String?,
      overallAverage: overallAverage,
      previousAverage: previousAverage,
      trend: trend,
      rank: 1, // Simplified
      totalStudents: classmates.length,
      attendanceRate: attendanceRate.toDouble(),
      assignmentsCompleted: submissions.length,
      totalAssignments: totalAssignments.length,
      subjectScores: subjectScores,
      progressHistory: _generateProgressHistory(overallAverage),
    );
  }

  /// Get class performance
  Future<ClassPerformanceModel> getClassPerformance(
    String classId, {
    String? term,
    String? academicYear,
  }) async {
    // Get class info
    final classInfo = await _supabase
        .from('classes')
        .select('name')
        .eq('id', classId)
        .single();

    // Get students in class
    final students = await _supabase
        .from('users')
        .select('id, name')
        .eq('role', 'student')
        .eq('class_id', classId);

    final studentIds = students.map((s) => s['id'] as String).toList();

    // Get all grades for the class
    double totalAverage = 0;
    int studentCount = 0;
    List<StudentPerformanceModel> studentPerformances = [];
    Map<String, List<double>> subjectScores = {};

    int aCount = 0, bCount = 0, cCount = 0, dCount = 0, fCount = 0;

    for (var studentId in studentIds) {
      try {
        final performance = await getStudentPerformance(studentId);
        studentPerformances.add(performance);
        totalAverage += performance.overallAverage;
        studentCount++;

        // Count grade distribution
        final avg = performance.overallAverage;
        if (avg >= 80) {
          aCount++;
        } else if (avg >= 70) {
          bCount++;
        } else if (avg >= 60) {
          cCount++;
        } else if (avg >= 50) {
          dCount++;
        } else {
          fCount++;
        }

        // Aggregate subject scores
        for (var entry in performance.subjectScores.entries) {
          subjectScores.putIfAbsent(entry.key, () => []).add(entry.value);
        }
      } catch (e) {
        // Skip students with no data
      }
    }

    final classAverage = studentCount > 0 ? totalAverage / studentCount : 0.0;

    // Calculate subject averages
    Map<String, double> subjectAverages = {};
    for (var entry in subjectScores.entries) {
      subjectAverages[entry.key] =
          entry.value.reduce((a, b) => a + b) / entry.value.length;
    }

    // Sort students by performance
    studentPerformances
        .sort((a, b) => b.overallAverage.compareTo(a.overallAverage));

    // Get attendance rate
    final attendanceData = await _supabase
        .from('attendance')
        .select('status')
        .inFilter('student_id', studentIds);

    final totalDays = attendanceData.length;
    final presentDays =
        attendanceData.where((a) => a['status'] == 'present').length;
    final attendanceRate =
        totalDays > 0 ? (presentDays / totalDays) * 100 : 100;

    return ClassPerformanceModel(
      classId: classId,
      className: classInfo['name'] as String? ?? 'Unknown',
      totalStudents: studentCount,
      classAverage: classAverage,
      previousAverage: classAverage * 0.97, // Mock
      trend: PerformanceTrend.stable,
      attendanceRate: attendanceRate.toDouble(),
      subjectAverages: subjectAverages,
      topStudents: studentPerformances.take(5).toList(),
      needsAttention:
          studentPerformances.where((s) => s.overallAverage < 50).toList(),
      gradeDistribution: GradeDistribution(
        aCount: aCount,
        bCount: bCount,
        cCount: cCount,
        dCount: dCount,
        fCount: fCount,
      ),
    );
  }

  /// Get school overview
  Future<SchoolOverviewModel> getSchoolOverview({
    String? schoolId,
  }) async {
    // Get counts
    final studentsCount =
        await _supabase.from('users').select('id').eq('role', 'student');

    final teachersCount =
        await _supabase.from('users').select('id').eq('role', 'teacher');

    final classesCount = await _supabase.from('classes').select('id');

    // Get overall average from all grades
    final allGrades = await _supabase.from('grades').select('score');

    double overallAverage = 0;
    if (allGrades.isNotEmpty) {
      final total = allGrades.fold<double>(
        0,
        (sum, g) => sum + (g['score'] as num).toDouble(),
      );
      overallAverage = total / allGrades.length;
    }

    // Get attendance rate
    final attendanceData = await _supabase.from('attendance').select('status');

    final totalDays = attendanceData.length;
    final presentDays =
        attendanceData.where((a) => a['status'] == 'present').length;
    final attendanceRate =
        totalDays > 0 ? (presentDays / totalDays) * 100 : 100;

    // Get payment collection rate
    final payments = await _supabase.from('payments').select('status, amount');

    double totalPaid = 0;
    double totalAmount = 0;
    for (var payment in payments) {
      totalAmount += (payment['amount'] as num).toDouble();
      if (payment['status'] == 'completed') {
        totalPaid += (payment['amount'] as num).toDouble();
      }
    }
    final paymentRate =
        totalAmount > 0 ? (totalPaid / totalAmount) * 100 : 100.0;

    return SchoolOverviewModel(
      totalStudents: studentsCount.length,
      totalTeachers: teachersCount.length,
      totalClasses: classesCount.length,
      overallAverage: overallAverage,
      attendanceRate: attendanceRate.toDouble(),
      paymentCollectionRate: paymentRate.toDouble(),
      monthlyTrend: _generateMonthlyTrend(overallAverage),
    );
  }

  /// Get subject performance comparison
  Future<Map<String, double>> getSubjectComparison({
    String? classId,
    String? term,
  }) async {
    var query = _supabase.from('grades').select('subject_name, score');

    if (classId != null) {
      query = query.eq('class_id', classId);
    }

    final grades = await query;

    Map<String, List<double>> subjectGrades = {};
    for (var grade in grades) {
      final subject = grade['subject_name'] as String;
      final score = (grade['score'] as num).toDouble();
      subjectGrades.putIfAbsent(subject, () => []).add(score);
    }

    Map<String, double> averages = {};
    for (var entry in subjectGrades.entries) {
      averages[entry.key] =
          entry.value.reduce((a, b) => a + b) / entry.value.length;
    }

    return averages;
  }

  /// Get attendance trends
  Future<List<PerformanceDataPoint>> getAttendanceTrends({
    String? classId,
    String? studentId,
    int days = 30,
  }) async {
    final startDate = DateTime.now().subtract(Duration(days: days));

    var query = _supabase
        .from('attendance')
        .select('date, status')
        .gte('date', startDate.toIso8601String());

    if (classId != null) {
      query = query.eq('class_id', classId);
    }
    if (studentId != null) {
      query = query.eq('student_id', studentId);
    }

    final data = await query.order('date');

    // Group by date
    Map<String, Map<String, int>> dailyAttendance = {};
    for (var record in data) {
      final date = record['date'] as String;
      final status = record['status'] as String;

      dailyAttendance.putIfAbsent(date, () => {'present': 0, 'total': 0});
      dailyAttendance[date]!['total'] = dailyAttendance[date]!['total']! + 1;
      if (status == 'present') {
        dailyAttendance[date]!['present'] =
            dailyAttendance[date]!['present']! + 1;
      }
    }

    return dailyAttendance.entries.map((entry) {
      final rate = entry.value['total']! > 0
          ? (entry.value['present']! / entry.value['total']!) * 100
          : 100.0;
      return PerformanceDataPoint(
        date: DateTime.parse(entry.key),
        value: rate,
      );
    }).toList();
  }

  /// Generate mock progress history
  List<PerformanceDataPoint> _generateProgressHistory(double currentAverage) {
    final List<PerformanceDataPoint> history = [];
    final now = DateTime.now();

    for (int i = 5; i >= 0; i--) {
      final date = now.subtract(Duration(days: i * 30));
      final variance = (i * 2 - 5).toDouble();
      history.add(PerformanceDataPoint(
        date: date,
        value: (currentAverage + variance).clamp(0, 100),
      ));
    }

    return history;
  }

  /// Generate mock monthly trend
  List<PerformanceDataPoint> _generateMonthlyTrend(double currentAverage) {
    final List<PerformanceDataPoint> trend = [];
    final now = DateTime.now();

    for (int i = 11; i >= 0; i--) {
      final date = DateTime(now.year, now.month - i, 1);
      final variance = (i % 3 - 1) * 3.0;
      trend.add(PerformanceDataPoint(
        date: date,
        value: (currentAverage + variance).clamp(0, 100),
        label: '${date.month}/${date.year}',
      ));
    }

    return trend;
  }
}
