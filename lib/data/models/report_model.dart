import 'package:equatable/equatable.dart';

/// Types of reports available
enum ReportType {
  termReport,
  annualReport,
  midTermReport,
  progressReport,
  transcripts,
}

/// Academic terms
enum AcademicTerm {
  first,
  second,
  third,
}

/// Report card model containing comprehensive student performance data
class ReportCardModel extends Equatable {
  final String id;
  final String studentId;
  final String studentName;
  final String studentAdmissionNumber;
  final String className;
  final String academicYear;
  final AcademicTerm term;
  final ReportType reportType;
  final String schoolName;
  final String schoolLogo;
  final String schoolAddress;
  final String schoolContact;
  final List<SubjectGradeModel> subjectGrades;
  final AttendanceSummaryModel attendance;
  final ConductReportModel conduct;
  final String classTeacherRemarks;
  final String headTeacherRemarks;
  final String classPosition;
  final int totalStudents;
  final double overallAverage;
  final String overallGrade;
  final DateTime generatedAt;
  final DateTime? nextTermResumption;
  final double? feesDue;
  final bool isPublished;

  const ReportCardModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.studentAdmissionNumber,
    required this.className,
    required this.academicYear,
    required this.term,
    required this.reportType,
    required this.schoolName,
    this.schoolLogo = '',
    this.schoolAddress = '',
    this.schoolContact = '',
    required this.subjectGrades,
    required this.attendance,
    required this.conduct,
    this.classTeacherRemarks = '',
    this.headTeacherRemarks = '',
    required this.classPosition,
    required this.totalStudents,
    required this.overallAverage,
    required this.overallGrade,
    required this.generatedAt,
    this.nextTermResumption,
    this.feesDue,
    this.isPublished = false,
  });

  String get termName {
    switch (term) {
      case AcademicTerm.first:
        return 'First Term';
      case AcademicTerm.second:
        return 'Second Term';
      case AcademicTerm.third:
        return 'Third Term';
    }
  }

  String get reportTypeName {
    switch (reportType) {
      case ReportType.termReport:
        return 'Terminal Report';
      case ReportType.annualReport:
        return 'Annual Report';
      case ReportType.midTermReport:
        return 'Mid-Term Report';
      case ReportType.progressReport:
        return 'Progress Report';
      case ReportType.transcripts:
        return 'Transcript';
    }
  }

  factory ReportCardModel.fromJson(Map<String, dynamic> json) {
    return ReportCardModel(
      id: json['id'] as String,
      studentId: json['student_id'] as String,
      studentName: json['student_name'] as String,
      studentAdmissionNumber: json['admission_number'] as String? ?? '',
      className: json['class_name'] as String,
      academicYear: json['academic_year'] as String,
      term: AcademicTerm.values.firstWhere(
        (e) => e.name == json['term'],
        orElse: () => AcademicTerm.first,
      ),
      reportType: ReportType.values.firstWhere(
        (e) => e.name == json['report_type'],
        orElse: () => ReportType.termReport,
      ),
      schoolName: json['school_name'] as String? ?? 'Public School',
      schoolLogo: json['school_logo'] as String? ?? '',
      schoolAddress: json['school_address'] as String? ?? '',
      schoolContact: json['school_contact'] as String? ?? '',
      subjectGrades: (json['subject_grades'] as List<dynamic>?)
              ?.map(
                  (e) => SubjectGradeModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      attendance: json['attendance'] != null
          ? AttendanceSummaryModel.fromJson(
              json['attendance'] as Map<String, dynamic>)
          : const AttendanceSummaryModel(),
      conduct: json['conduct'] != null
          ? ConductReportModel.fromJson(json['conduct'] as Map<String, dynamic>)
          : const ConductReportModel(),
      classTeacherRemarks: json['class_teacher_remarks'] as String? ?? '',
      headTeacherRemarks: json['head_teacher_remarks'] as String? ?? '',
      classPosition: json['class_position'] as String? ?? '-',
      totalStudents: json['total_students'] as int? ?? 0,
      overallAverage: (json['overall_average'] as num?)?.toDouble() ?? 0.0,
      overallGrade: json['overall_grade'] as String? ?? '-',
      generatedAt: json['generated_at'] != null
          ? DateTime.parse(json['generated_at'] as String)
          : DateTime.now(),
      nextTermResumption: json['next_term_resumption'] != null
          ? DateTime.parse(json['next_term_resumption'] as String)
          : null,
      feesDue: (json['fees_due'] as num?)?.toDouble(),
      isPublished: json['is_published'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_id': studentId,
      'student_name': studentName,
      'admission_number': studentAdmissionNumber,
      'class_name': className,
      'academic_year': academicYear,
      'term': term.name,
      'report_type': reportType.name,
      'school_name': schoolName,
      'school_logo': schoolLogo,
      'school_address': schoolAddress,
      'school_contact': schoolContact,
      'subject_grades': subjectGrades.map((e) => e.toJson()).toList(),
      'attendance': attendance.toJson(),
      'conduct': conduct.toJson(),
      'class_teacher_remarks': classTeacherRemarks,
      'head_teacher_remarks': headTeacherRemarks,
      'class_position': classPosition,
      'total_students': totalStudents,
      'overall_average': overallAverage,
      'overall_grade': overallGrade,
      'generated_at': generatedAt.toIso8601String(),
      'next_term_resumption': nextTermResumption?.toIso8601String(),
      'fees_due': feesDue,
      'is_published': isPublished,
    };
  }

  ReportCardModel copyWith({
    String? id,
    String? studentId,
    String? studentName,
    String? studentAdmissionNumber,
    String? className,
    String? academicYear,
    AcademicTerm? term,
    ReportType? reportType,
    String? schoolName,
    String? schoolLogo,
    String? schoolAddress,
    String? schoolContact,
    List<SubjectGradeModel>? subjectGrades,
    AttendanceSummaryModel? attendance,
    ConductReportModel? conduct,
    String? classTeacherRemarks,
    String? headTeacherRemarks,
    String? classPosition,
    int? totalStudents,
    double? overallAverage,
    String? overallGrade,
    DateTime? generatedAt,
    DateTime? nextTermResumption,
    double? feesDue,
    bool? isPublished,
  }) {
    return ReportCardModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      studentAdmissionNumber:
          studentAdmissionNumber ?? this.studentAdmissionNumber,
      className: className ?? this.className,
      academicYear: academicYear ?? this.academicYear,
      term: term ?? this.term,
      reportType: reportType ?? this.reportType,
      schoolName: schoolName ?? this.schoolName,
      schoolLogo: schoolLogo ?? this.schoolLogo,
      schoolAddress: schoolAddress ?? this.schoolAddress,
      schoolContact: schoolContact ?? this.schoolContact,
      subjectGrades: subjectGrades ?? this.subjectGrades,
      attendance: attendance ?? this.attendance,
      conduct: conduct ?? this.conduct,
      classTeacherRemarks: classTeacherRemarks ?? this.classTeacherRemarks,
      headTeacherRemarks: headTeacherRemarks ?? this.headTeacherRemarks,
      classPosition: classPosition ?? this.classPosition,
      totalStudents: totalStudents ?? this.totalStudents,
      overallAverage: overallAverage ?? this.overallAverage,
      overallGrade: overallGrade ?? this.overallGrade,
      generatedAt: generatedAt ?? this.generatedAt,
      nextTermResumption: nextTermResumption ?? this.nextTermResumption,
      feesDue: feesDue ?? this.feesDue,
      isPublished: isPublished ?? this.isPublished,
    );
  }

  @override
  List<Object?> get props => [
        id,
        studentId,
        studentName,
        studentAdmissionNumber,
        className,
        academicYear,
        term,
        reportType,
        schoolName,
        schoolLogo,
        schoolAddress,
        schoolContact,
        subjectGrades,
        attendance,
        conduct,
        classTeacherRemarks,
        headTeacherRemarks,
        classPosition,
        totalStudents,
        overallAverage,
        overallGrade,
        generatedAt,
        nextTermResumption,
        feesDue,
        isPublished,
      ];
}

/// Subject grade model
class SubjectGradeModel extends Equatable {
  final String subjectId;
  final String subjectName;
  final double classScore; // 30% typically
  final double examScore; // 70% typically
  final double totalScore;
  final String grade;
  final String remark;
  final String teacherName;
  final int? subjectPosition;
  final double? classAverage;
  final double? highestScore;
  final double? lowestScore;

  const SubjectGradeModel({
    required this.subjectId,
    required this.subjectName,
    required this.classScore,
    required this.examScore,
    required this.totalScore,
    required this.grade,
    required this.remark,
    this.teacherName = '',
    this.subjectPosition,
    this.classAverage,
    this.highestScore,
    this.lowestScore,
  });

  /// Convert score to Ghana grading system
  static String getGhanaGrade(double score) {
    if (score >= 80) return 'A1';
    if (score >= 75) return 'B2';
    if (score >= 70) return 'B3';
    if (score >= 65) return 'C4';
    if (score >= 60) return 'C5';
    if (score >= 55) return 'C6';
    if (score >= 50) return 'D7';
    if (score >= 45) return 'E8';
    return 'F9';
  }

  static String getGradeRemark(double score) {
    if (score >= 80) return 'Excellent';
    if (score >= 75) return 'Very Good';
    if (score >= 70) return 'Good';
    if (score >= 65) return 'Credit';
    if (score >= 60) return 'Credit';
    if (score >= 55) return 'Credit';
    if (score >= 50) return 'Pass';
    if (score >= 45) return 'Pass';
    return 'Fail';
  }

  factory SubjectGradeModel.fromJson(Map<String, dynamic> json) {
    final totalScore = (json['total_score'] as num?)?.toDouble() ?? 0.0;
    return SubjectGradeModel(
      subjectId: json['subject_id'] as String,
      subjectName: json['subject_name'] as String,
      classScore: (json['class_score'] as num?)?.toDouble() ?? 0.0,
      examScore: (json['exam_score'] as num?)?.toDouble() ?? 0.0,
      totalScore: totalScore,
      grade: json['grade'] as String? ?? getGhanaGrade(totalScore),
      remark: json['remark'] as String? ?? getGradeRemark(totalScore),
      teacherName: json['teacher_name'] as String? ?? '',
      subjectPosition: json['subject_position'] as int?,
      classAverage: (json['class_average'] as num?)?.toDouble(),
      highestScore: (json['highest_score'] as num?)?.toDouble(),
      lowestScore: (json['lowest_score'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'subject_id': subjectId,
      'subject_name': subjectName,
      'class_score': classScore,
      'exam_score': examScore,
      'total_score': totalScore,
      'grade': grade,
      'remark': remark,
      'teacher_name': teacherName,
      'subject_position': subjectPosition,
      'class_average': classAverage,
      'highest_score': highestScore,
      'lowest_score': lowestScore,
    };
  }

  @override
  List<Object?> get props => [
        subjectId,
        subjectName,
        classScore,
        examScore,
        totalScore,
        grade,
        remark,
        teacherName,
        subjectPosition,
        classAverage,
        highestScore,
        lowestScore,
      ];
}

/// Attendance summary for report
class AttendanceSummaryModel extends Equatable {
  final int totalDays;
  final int daysPresent;
  final int daysAbsent;
  final int daysLate;
  final int daysExcused;
  final double attendancePercentage;

  const AttendanceSummaryModel({
    this.totalDays = 0,
    this.daysPresent = 0,
    this.daysAbsent = 0,
    this.daysLate = 0,
    this.daysExcused = 0,
    this.attendancePercentage = 0.0,
  });

  String get attendanceRemark {
    if (attendancePercentage >= 95) return 'Excellent';
    if (attendancePercentage >= 85) return 'Very Good';
    if (attendancePercentage >= 75) return 'Good';
    if (attendancePercentage >= 65) return 'Satisfactory';
    return 'Needs Improvement';
  }

  factory AttendanceSummaryModel.fromJson(Map<String, dynamic> json) {
    final totalDays = json['total_days'] as int? ?? 0;
    final daysPresent = json['days_present'] as int? ?? 0;
    return AttendanceSummaryModel(
      totalDays: totalDays,
      daysPresent: daysPresent,
      daysAbsent: json['days_absent'] as int? ?? 0,
      daysLate: json['days_late'] as int? ?? 0,
      daysExcused: json['days_excused'] as int? ?? 0,
      attendancePercentage: totalDays > 0
          ? (json['attendance_percentage'] as num?)?.toDouble() ??
              (daysPresent / totalDays * 100)
          : 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_days': totalDays,
      'days_present': daysPresent,
      'days_absent': daysAbsent,
      'days_late': daysLate,
      'days_excused': daysExcused,
      'attendance_percentage': attendancePercentage,
    };
  }

  @override
  List<Object?> get props => [
        totalDays,
        daysPresent,
        daysAbsent,
        daysLate,
        daysExcused,
        attendancePercentage,
      ];
}

/// Conduct/behavior report model
class ConductReportModel extends Equatable {
  final String punctuality;
  final String attentiveness;
  final String neatness;
  final String politeness;
  final String honesty;
  final String relationshipWithOthers;
  final String attitude;
  final String sportParticipation;
  final String extracurricularActivities;
  final String overallConduct;
  final String comments;

  const ConductReportModel({
    this.punctuality = 'Good',
    this.attentiveness = 'Good',
    this.neatness = 'Good',
    this.politeness = 'Good',
    this.honesty = 'Good',
    this.relationshipWithOthers = 'Good',
    this.attitude = 'Good',
    this.sportParticipation = 'Good',
    this.extracurricularActivities = 'Fair',
    this.overallConduct = 'Good',
    this.comments = '',
  });

  factory ConductReportModel.fromJson(Map<String, dynamic> json) {
    return ConductReportModel(
      punctuality: json['punctuality'] as String? ?? 'Good',
      attentiveness: json['attentiveness'] as String? ?? 'Good',
      neatness: json['neatness'] as String? ?? 'Good',
      politeness: json['politeness'] as String? ?? 'Good',
      honesty: json['honesty'] as String? ?? 'Good',
      relationshipWithOthers:
          json['relationship_with_others'] as String? ?? 'Good',
      attitude: json['attitude'] as String? ?? 'Good',
      sportParticipation: json['sport_participation'] as String? ?? 'Good',
      extracurricularActivities:
          json['extracurricular_activities'] as String? ?? 'Fair',
      overallConduct: json['overall_conduct'] as String? ?? 'Good',
      comments: json['comments'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'punctuality': punctuality,
      'attentiveness': attentiveness,
      'neatness': neatness,
      'politeness': politeness,
      'honesty': honesty,
      'relationship_with_others': relationshipWithOthers,
      'attitude': attitude,
      'sport_participation': sportParticipation,
      'extracurricular_activities': extracurricularActivities,
      'overall_conduct': overallConduct,
      'comments': comments,
    };
  }

  @override
  List<Object?> get props => [
        punctuality,
        attentiveness,
        neatness,
        politeness,
        honesty,
        relationshipWithOthers,
        attitude,
        sportParticipation,
        extracurricularActivities,
        overallConduct,
        comments,
      ];
}
