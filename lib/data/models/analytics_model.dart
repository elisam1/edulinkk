import 'package:equatable/equatable.dart';

/// Analytics Period
enum AnalyticsPeriod {
  daily,
  weekly,
  monthly,
  termly,
  yearly,
}

extension AnalyticsPeriodExtension on AnalyticsPeriod {
  String get displayName {
    switch (this) {
      case AnalyticsPeriod.daily:
        return 'Daily';
      case AnalyticsPeriod.weekly:
        return 'Weekly';
      case AnalyticsPeriod.monthly:
        return 'Monthly';
      case AnalyticsPeriod.termly:
        return 'Termly';
      case AnalyticsPeriod.yearly:
        return 'Yearly';
    }
  }
}

/// Performance Trend
enum PerformanceTrend {
  improving,
  stable,
  declining,
}

extension PerformanceTrendExtension on PerformanceTrend {
  String get displayName {
    switch (this) {
      case PerformanceTrend.improving:
        return 'Improving';
      case PerformanceTrend.stable:
        return 'Stable';
      case PerformanceTrend.declining:
        return 'Declining';
    }
  }
}

/// Student Performance Model
class StudentPerformanceModel extends Equatable {
  final String studentId;
  final String studentName;
  final String? className;
  final double overallAverage;
  final double previousAverage;
  final PerformanceTrend trend;
  final int rank;
  final int totalStudents;
  final double attendanceRate;
  final int assignmentsCompleted;
  final int totalAssignments;
  final Map<String, double> subjectScores;
  final List<PerformanceDataPoint> progressHistory;

  const StudentPerformanceModel({
    required this.studentId,
    required this.studentName,
    this.className,
    required this.overallAverage,
    required this.previousAverage,
    required this.trend,
    required this.rank,
    required this.totalStudents,
    required this.attendanceRate,
    required this.assignmentsCompleted,
    required this.totalAssignments,
    this.subjectScores = const {},
    this.progressHistory = const [],
  });

  factory StudentPerformanceModel.fromJson(Map<String, dynamic> json) {
    return StudentPerformanceModel(
      studentId: json['student_id'] as String,
      studentName: json['student_name'] as String? ?? 'Unknown',
      className: json['class_name'] as String?,
      overallAverage: (json['overall_average'] as num?)?.toDouble() ?? 0,
      previousAverage: (json['previous_average'] as num?)?.toDouble() ?? 0,
      trend: PerformanceTrend.values.firstWhere(
        (e) => e.name == json['trend'],
        orElse: () => PerformanceTrend.stable,
      ),
      rank: json['rank'] as int? ?? 0,
      totalStudents: json['total_students'] as int? ?? 0,
      attendanceRate: (json['attendance_rate'] as num?)?.toDouble() ?? 0,
      assignmentsCompleted: json['assignments_completed'] as int? ?? 0,
      totalAssignments: json['total_assignments'] as int? ?? 0,
      subjectScores: json['subject_scores'] != null
          ? Map<String, double>.from(
              (json['subject_scores'] as Map).map(
                (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
              ),
            )
          : {},
      progressHistory: json['progress_history'] != null
          ? (json['progress_history'] as List)
              .map((e) => PerformanceDataPoint.fromJson(e))
              .toList()
          : [],
    );
  }

  double get changePercent {
    if (previousAverage == 0) return 0;
    return ((overallAverage - previousAverage) / previousAverage) * 100;
  }

  double get assignmentCompletionRate {
    if (totalAssignments == 0) return 100;
    return (assignmentsCompleted / totalAssignments) * 100;
  }

  String get rankDisplay => '$rank of $totalStudents';

  @override
  List<Object?> get props => [
        studentId,
        overallAverage,
        trend,
        rank,
        attendanceRate,
      ];
}

/// Class Performance Model
class ClassPerformanceModel extends Equatable {
  final String classId;
  final String className;
  final int totalStudents;
  final double classAverage;
  final double previousAverage;
  final PerformanceTrend trend;
  final double attendanceRate;
  final Map<String, double> subjectAverages;
  final List<StudentPerformanceModel> topStudents;
  final List<StudentPerformanceModel> needsAttention;
  final GradeDistribution gradeDistribution;

  const ClassPerformanceModel({
    required this.classId,
    required this.className,
    required this.totalStudents,
    required this.classAverage,
    required this.previousAverage,
    required this.trend,
    required this.attendanceRate,
    this.subjectAverages = const {},
    this.topStudents = const [],
    this.needsAttention = const [],
    required this.gradeDistribution,
  });

  factory ClassPerformanceModel.fromJson(Map<String, dynamic> json) {
    return ClassPerformanceModel(
      classId: json['class_id'] as String,
      className: json['class_name'] as String? ?? 'Unknown',
      totalStudents: json['total_students'] as int? ?? 0,
      classAverage: (json['class_average'] as num?)?.toDouble() ?? 0,
      previousAverage: (json['previous_average'] as num?)?.toDouble() ?? 0,
      trend: PerformanceTrend.values.firstWhere(
        (e) => e.name == json['trend'],
        orElse: () => PerformanceTrend.stable,
      ),
      attendanceRate: (json['attendance_rate'] as num?)?.toDouble() ?? 0,
      subjectAverages: json['subject_averages'] != null
          ? Map<String, double>.from(
              (json['subject_averages'] as Map).map(
                (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
              ),
            )
          : {},
      topStudents: json['top_students'] != null
          ? (json['top_students'] as List)
              .map((e) => StudentPerformanceModel.fromJson(e))
              .toList()
          : [],
      needsAttention: json['needs_attention'] != null
          ? (json['needs_attention'] as List)
              .map((e) => StudentPerformanceModel.fromJson(e))
              .toList()
          : [],
      gradeDistribution: json['grade_distribution'] != null
          ? GradeDistribution.fromJson(json['grade_distribution'])
          : const GradeDistribution(),
    );
  }

  @override
  List<Object?> get props => [
        classId,
        classAverage,
        totalStudents,
        trend,
      ];
}

/// Grade Distribution
class GradeDistribution extends Equatable {
  final int aCount;
  final int bCount;
  final int cCount;
  final int dCount;
  final int fCount;

  const GradeDistribution({
    this.aCount = 0,
    this.bCount = 0,
    this.cCount = 0,
    this.dCount = 0,
    this.fCount = 0,
  });

  factory GradeDistribution.fromJson(Map<String, dynamic> json) {
    return GradeDistribution(
      aCount: json['a_count'] as int? ?? 0,
      bCount: json['b_count'] as int? ?? 0,
      cCount: json['c_count'] as int? ?? 0,
      dCount: json['d_count'] as int? ?? 0,
      fCount: json['f_count'] as int? ?? 0,
    );
  }

  int get total => aCount + bCount + cCount + dCount + fCount;

  double getPercentage(int count) {
    if (total == 0) return 0;
    return (count / total) * 100;
  }

  @override
  List<Object?> get props => [aCount, bCount, cCount, dCount, fCount];
}

/// Performance Data Point (for charts)
class PerformanceDataPoint extends Equatable {
  final DateTime date;
  final double value;
  final String? label;

  const PerformanceDataPoint({
    required this.date,
    required this.value,
    this.label,
  });

  factory PerformanceDataPoint.fromJson(Map<String, dynamic> json) {
    return PerformanceDataPoint(
      date: DateTime.parse(json['date'] as String),
      value: (json['value'] as num).toDouble(),
      label: json['label'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'value': value,
      'label': label,
    };
  }

  @override
  List<Object?> get props => [date, value];
}

/// School Overview Model
class SchoolOverviewModel extends Equatable {
  final int totalStudents;
  final int totalTeachers;
  final int totalClasses;
  final double overallAverage;
  final double attendanceRate;
  final double paymentCollectionRate;
  final Map<String, ClassPerformanceModel> classSummaries;
  final List<PerformanceDataPoint> monthlyTrend;

  const SchoolOverviewModel({
    required this.totalStudents,
    required this.totalTeachers,
    required this.totalClasses,
    required this.overallAverage,
    required this.attendanceRate,
    required this.paymentCollectionRate,
    this.classSummaries = const {},
    this.monthlyTrend = const [],
  });

  factory SchoolOverviewModel.fromJson(Map<String, dynamic> json) {
    return SchoolOverviewModel(
      totalStudents: json['total_students'] as int? ?? 0,
      totalTeachers: json['total_teachers'] as int? ?? 0,
      totalClasses: json['total_classes'] as int? ?? 0,
      overallAverage: (json['overall_average'] as num?)?.toDouble() ?? 0,
      attendanceRate: (json['attendance_rate'] as num?)?.toDouble() ?? 0,
      paymentCollectionRate:
          (json['payment_collection_rate'] as num?)?.toDouble() ?? 0,
      classSummaries: json['class_summaries'] != null
          ? (json['class_summaries'] as Map).map(
              (k, v) => MapEntry(
                k.toString(),
                ClassPerformanceModel.fromJson(v),
              ),
            )
          : {},
      monthlyTrend: json['monthly_trend'] != null
          ? (json['monthly_trend'] as List)
              .map((e) => PerformanceDataPoint.fromJson(e))
              .toList()
          : [],
    );
  }

  @override
  List<Object?> get props => [
        totalStudents,
        totalTeachers,
        overallAverage,
        attendanceRate,
      ];
}
