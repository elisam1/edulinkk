import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/report_model.dart';

/// Repository for managing student report cards and data retrieval
class ReportRepository {
  final SupabaseClient _supabase;

  ReportRepository({SupabaseClient? supabase})
      : _supabase = supabase ?? Supabase.instance.client;

  /// Generate a report card for a student
  Future<ReportCardModel> generateReportCard({
    required String studentId,
    required String academicYear,
    required AcademicTerm term,
    ReportType reportType = ReportType.termReport,
  }) async {
    try {
      // Get student info
      final studentData = await _supabase
          .from('users')
          .select('*, classes:class_id(*), schools:school_id(*)')
          .eq('id', studentId)
          .single();

      // Get school info
      final school = studentData['schools'] as Map<String, dynamic>?;
      final classData = studentData['classes'] as Map<String, dynamic>?;

      // Get grades for the term
      final gradesData = await _supabase
          .from('grades')
          .select(
              '*, subjects:subject_id(name), teachers:teacher_id(full_name)')
          .eq('student_id', studentId)
          .eq('academic_year', academicYear)
          .eq('term', term.name);

      // Calculate subject grades with class statistics
      final subjectGrades = <SubjectGradeModel>[];
      for (final grade in gradesData) {
        final subjectId = grade['subject_id'] as String;
        final subjectName =
            (grade['subjects'] as Map<String, dynamic>?)?['name'] as String? ??
                'Unknown';
        final teacherName = (grade['teachers']
                as Map<String, dynamic>?)?['full_name'] as String? ??
            '';

        final classScore = (grade['class_score'] as num?)?.toDouble() ?? 0.0;
        final examScore = (grade['exam_score'] as num?)?.toDouble() ?? 0.0;
        final totalScore = (grade['total_score'] as num?)?.toDouble() ??
            (classScore + examScore);

        // Get class statistics for this subject
        final classStats = await _getSubjectClassStats(
          subjectId: subjectId,
          classId: studentData['class_id'] as String?,
          academicYear: academicYear,
          term: term,
        );

        // Get student position in subject
        final position = await _getSubjectPosition(
          studentId: studentId,
          subjectId: subjectId,
          classId: studentData['class_id'] as String?,
          academicYear: academicYear,
          term: term,
        );

        subjectGrades.add(SubjectGradeModel(
          subjectId: subjectId,
          subjectName: subjectName,
          classScore: classScore,
          examScore: examScore,
          totalScore: totalScore,
          grade: grade['grade'] as String? ??
              SubjectGradeModel.getGhanaGrade(totalScore),
          remark: grade['remark'] as String? ??
              SubjectGradeModel.getGradeRemark(totalScore),
          teacherName: teacherName,
          subjectPosition: position,
          classAverage: classStats['average'],
          highestScore: classStats['highest'],
          lowestScore: classStats['lowest'],
        ));
      }

      // Get attendance summary
      final attendance = await _getAttendanceSummary(
        studentId: studentId,
        academicYear: academicYear,
        term: term,
      );

      // Get conduct report
      final conduct = await _getConductReport(
        studentId: studentId,
        academicYear: academicYear,
        term: term,
      );

      // Calculate overall statistics
      final overallAverage = subjectGrades.isEmpty
          ? 0.0
          : subjectGrades.map((g) => g.totalScore).reduce((a, b) => a + b) /
              subjectGrades.length;

      // Get class position
      final classPosition = await _getClassPosition(
        studentId: studentId,
        classId: studentData['class_id'] as String?,
        academicYear: academicYear,
        term: term,
      );

      // Get total students in class
      final totalStudentsResult = await _supabase
          .from('users')
          .select('id')
          .eq('class_id', studentData['class_id'] as String? ?? '')
          .eq('role', 'student');
      final totalStudents = (totalStudentsResult as List).length;

      // Get teacher remarks
      final remarks = await _getTeacherRemarks(
        studentId: studentId,
        academicYear: academicYear,
        term: term,
      );

      final reportId =
          '${studentId}_${academicYear}_${term.name}_${DateTime.now().millisecondsSinceEpoch}';

      return ReportCardModel(
        id: reportId,
        studentId: studentId,
        studentName: studentData['full_name'] as String? ?? 'Unknown Student',
        studentAdmissionNumber:
            studentData['admission_number'] as String? ?? '',
        className: classData?['name'] as String? ?? 'Unknown Class',
        academicYear: academicYear,
        term: term,
        reportType: reportType,
        schoolName: school?['name'] as String? ?? 'Public School',
        schoolLogo: school?['logo_url'] as String? ?? '',
        schoolAddress: school?['address'] as String? ?? '',
        schoolContact: school?['phone'] as String? ?? '',
        subjectGrades: subjectGrades,
        attendance: attendance,
        conduct: conduct,
        classTeacherRemarks: remarks['class_teacher'] ?? '',
        headTeacherRemarks: remarks['head_teacher'] ?? '',
        classPosition: classPosition,
        totalStudents: totalStudents,
        overallAverage: overallAverage,
        overallGrade: SubjectGradeModel.getGhanaGrade(overallAverage),
        generatedAt: DateTime.now(),
        isPublished: false,
      );
    } catch (e) {
      throw Exception('Failed to generate report card: $e');
    }
  }

  /// Get class statistics for a subject
  Future<Map<String, double?>> _getSubjectClassStats({
    required String subjectId,
    String? classId,
    required String academicYear,
    required AcademicTerm term,
  }) async {
    if (classId == null) {
      return {'average': null, 'highest': null, 'lowest': null};
    }

    try {
      // Get all grades for this subject in this class
      final result = await _supabase.rpc('get_subject_class_stats', params: {
        'p_subject_id': subjectId,
        'p_class_id': classId,
        'p_academic_year': academicYear,
        'p_term': term.name,
      });

      if (result != null && result is Map) {
        return {
          'average': (result['average'] as num?)?.toDouble(),
          'highest': (result['highest'] as num?)?.toDouble(),
          'lowest': (result['lowest'] as num?)?.toDouble(),
        };
      }
    } catch (e) {
      // If RPC doesn't exist, calculate manually
      final grades = await _supabase
          .from('grades')
          .select('total_score, users!inner(class_id)')
          .eq('subject_id', subjectId)
          .eq('academic_year', academicYear)
          .eq('term', term.name)
          .eq('users.class_id', classId);

      if (grades.isNotEmpty) {
        final scores = (grades as List)
            .map((g) => (g['total_score'] as num?)?.toDouble() ?? 0.0)
            .toList();
        scores.sort();
        return {
          'average': scores.reduce((a, b) => a + b) / scores.length,
          'highest': scores.last,
          'lowest': scores.first,
        };
      }
    }

    return {'average': null, 'highest': null, 'lowest': null};
  }

  /// Get student position in a subject
  Future<int?> _getSubjectPosition({
    required String studentId,
    required String subjectId,
    String? classId,
    required String academicYear,
    required AcademicTerm term,
  }) async {
    if (classId == null) return null;

    try {
      final grades = await _supabase
          .from('grades')
          .select('student_id, total_score, users!inner(class_id)')
          .eq('subject_id', subjectId)
          .eq('academic_year', academicYear)
          .eq('term', term.name)
          .eq('users.class_id', classId)
          .order('total_score', ascending: false);

      final sortedGrades = grades as List;
      for (int i = 0; i < sortedGrades.length; i++) {
        if (sortedGrades[i]['student_id'] == studentId) {
          return i + 1;
        }
      }
    } catch (e) {
      // Position calculation failed
    }
    return null;
  }

  /// Get attendance summary for student
  Future<AttendanceSummaryModel> _getAttendanceSummary({
    required String studentId,
    required String academicYear,
    required AcademicTerm term,
  }) async {
    try {
      final attendance = await _supabase
          .from('attendance')
          .select()
          .eq('student_id', studentId)
          .eq('academic_year', academicYear)
          .eq('term', term.name);

      if (attendance.isEmpty) {
        return const AttendanceSummaryModel();
      }

      final records = attendance as List;
      final totalDays = records.length;
      final daysPresent = records.where((r) => r['status'] == 'present').length;
      final daysAbsent = records.where((r) => r['status'] == 'absent').length;
      final daysLate = records.where((r) => r['status'] == 'late').length;
      final daysExcused = records.where((r) => r['status'] == 'excused').length;

      return AttendanceSummaryModel(
        totalDays: totalDays,
        daysPresent: daysPresent,
        daysAbsent: daysAbsent,
        daysLate: daysLate,
        daysExcused: daysExcused,
        attendancePercentage:
            totalDays > 0 ? (daysPresent / totalDays) * 100 : 0.0,
      );
    } catch (e) {
      return const AttendanceSummaryModel();
    }
  }

  /// Get conduct report
  Future<ConductReportModel> _getConductReport({
    required String studentId,
    required String academicYear,
    required AcademicTerm term,
  }) async {
    try {
      final conduct = await _supabase
          .from('conduct_reports')
          .select()
          .eq('student_id', studentId)
          .eq('academic_year', academicYear)
          .eq('term', term.name)
          .maybeSingle();

      if (conduct != null) {
        return ConductReportModel.fromJson(conduct);
      }
    } catch (e) {
      // Conduct table might not exist
    }
    return const ConductReportModel();
  }

  /// Get class position
  Future<String> _getClassPosition({
    required String studentId,
    String? classId,
    required String academicYear,
    required AcademicTerm term,
  }) async {
    if (classId == null) return '-';

    try {
      // Get all students' averages in the class
      final result = await _supabase.rpc('get_class_rankings', params: {
        'p_class_id': classId,
        'p_academic_year': academicYear,
        'p_term': term.name,
      });

      if (result != null && result is List) {
        for (int i = 0; i < result.length; i++) {
          if (result[i]['student_id'] == studentId) {
            return '${i + 1}${_getOrdinalSuffix(i + 1)}';
          }
        }
      }
    } catch (e) {
      // Calculate manually
      final allStudents = await _supabase
          .from('users')
          .select('id')
          .eq('class_id', classId)
          .eq('role', 'student');

      final studentAverages = <String, double>{};
      for (final student in allStudents as List) {
        final grades = await _supabase
            .from('grades')
            .select('total_score')
            .eq('student_id', student['id'])
            .eq('academic_year', academicYear)
            .eq('term', term.name);

        if ((grades as List).isNotEmpty) {
          final avg = grades
                  .map((g) => (g['total_score'] as num?)?.toDouble() ?? 0.0)
                  .reduce((a, b) => a + b) /
              grades.length;
          studentAverages[student['id'] as String] = avg;
        }
      }

      // Sort and find position
      final sortedStudents = studentAverages.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      for (int i = 0; i < sortedStudents.length; i++) {
        if (sortedStudents[i].key == studentId) {
          return '${i + 1}${_getOrdinalSuffix(i + 1)}';
        }
      }
    }
    return '-';
  }

  String _getOrdinalSuffix(int number) {
    if (number >= 11 && number <= 13) return 'th';
    switch (number % 10) {
      case 1:
        return 'st';
      case 2:
        return 'nd';
      case 3:
        return 'rd';
      default:
        return 'th';
    }
  }

  /// Get teacher remarks
  Future<Map<String, String>> _getTeacherRemarks({
    required String studentId,
    required String academicYear,
    required AcademicTerm term,
  }) async {
    try {
      final remarks = await _supabase
          .from('report_remarks')
          .select()
          .eq('student_id', studentId)
          .eq('academic_year', academicYear)
          .eq('term', term.name)
          .maybeSingle();

      if (remarks != null) {
        return {
          'class_teacher': remarks['class_teacher_remarks'] as String? ?? '',
          'head_teacher': remarks['head_teacher_remarks'] as String? ?? '',
        };
      }
    } catch (e) {
      // Remarks table might not exist
    }
    return {'class_teacher': '', 'head_teacher': ''};
  }

  /// Save teacher remarks for a student
  Future<void> saveRemarks({
    required String studentId,
    required String academicYear,
    required AcademicTerm term,
    String? classTeacherRemarks,
    String? headTeacherRemarks,
  }) async {
    try {
      await _supabase.from('report_remarks').upsert({
        'student_id': studentId,
        'academic_year': academicYear,
        'term': term.name,
        'class_teacher_remarks': classTeacherRemarks,
        'head_teacher_remarks': headTeacherRemarks,
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'student_id,academic_year,term');
    } catch (e) {
      throw Exception('Failed to save remarks: $e');
    }
  }

  /// Save conduct report
  Future<void> saveConductReport({
    required String studentId,
    required String academicYear,
    required AcademicTerm term,
    required ConductReportModel conduct,
  }) async {
    try {
      await _supabase.from('conduct_reports').upsert({
        'student_id': studentId,
        'academic_year': academicYear,
        'term': term.name,
        ...conduct.toJson(),
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'student_id,academic_year,term');
    } catch (e) {
      throw Exception('Failed to save conduct report: $e');
    }
  }

  /// Get all report cards for a student
  Future<List<ReportCardModel>> getStudentReports(String studentId) async {
    final reports = <ReportCardModel>[];

    try {
      // Get unique academic years and terms the student has grades for
      final grades = await _supabase
          .from('grades')
          .select('academic_year, term')
          .eq('student_id', studentId);

      // Get unique combinations
      final uniqueReports = <String>{};
      for (final grade in grades as List) {
        uniqueReports.add('${grade['academic_year']}_${grade['term']}');
      }

      // Generate report for each
      for (final key in uniqueReports) {
        final parts = key.split('_');
        if (parts.length == 2) {
          final term = AcademicTerm.values.firstWhere(
            (t) => t.name == parts[1],
            orElse: () => AcademicTerm.first,
          );

          final report = await generateReportCard(
            studentId: studentId,
            academicYear: parts[0],
            term: term,
          );
          reports.add(report);
        }
      }

      // Sort by date descending
      reports.sort((a, b) {
        final yearCompare = b.academicYear.compareTo(a.academicYear);
        if (yearCompare != 0) return yearCompare;
        return b.term.index.compareTo(a.term.index);
      });
    } catch (e) {
      throw Exception('Failed to get student reports: $e');
    }

    return reports;
  }

  /// Get all report cards for students in a class (for teachers)
  Future<List<ReportCardModel>> getClassReports({
    required String classId,
    required String academicYear,
    required AcademicTerm term,
  }) async {
    final reports = <ReportCardModel>[];

    try {
      final students = await _supabase
          .from('users')
          .select('id')
          .eq('class_id', classId)
          .eq('role', 'student');

      for (final student in students as List) {
        try {
          final report = await generateReportCard(
            studentId: student['id'] as String,
            academicYear: academicYear,
            term: term,
          );
          reports.add(report);
        } catch (e) {
          // Skip students with no grades
          continue;
        }
      }

      // Sort by class position
      reports.sort((a, b) {
        final posA =
            int.tryParse(a.classPosition.replaceAll(RegExp(r'[^0-9]'), '')) ??
                999;
        final posB =
            int.tryParse(b.classPosition.replaceAll(RegExp(r'[^0-9]'), '')) ??
                999;
        return posA.compareTo(posB);
      });
    } catch (e) {
      throw Exception('Failed to get class reports: $e');
    }

    return reports;
  }

  /// Publish report cards for a class
  Future<void> publishClassReports({
    required String classId,
    required String academicYear,
    required AcademicTerm term,
    DateTime? nextTermResumption,
  }) async {
    try {
      await _supabase.from('published_reports').upsert({
        'class_id': classId,
        'academic_year': academicYear,
        'term': term.name,
        'is_published': true,
        'next_term_resumption': nextTermResumption?.toIso8601String(),
        'published_at': DateTime.now().toIso8601String(),
      }, onConflict: 'class_id,academic_year,term');

      // Notify parents
      final students = await _supabase
          .from('users')
          .select('id')
          .eq('class_id', classId)
          .eq('role', 'student');

      for (final student in students as List) {
        await _supabase.from('notifications').insert({
          'user_id': student['id'],
          'title': 'Report Card Available',
          'message':
              'Your ${term.name} term report card for $academicYear is now available.',
          'type': 'report',
          'created_at': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      throw Exception('Failed to publish reports: $e');
    }
  }
}
