import 'package:equatable/equatable.dart';

/// Assignment Status enum
enum AssignmentStatus {
  draft,
  published,
  closed,
}

extension AssignmentStatusExtension on AssignmentStatus {
  String get displayName {
    switch (this) {
      case AssignmentStatus.draft:
        return 'Draft';
      case AssignmentStatus.published:
        return 'Published';
      case AssignmentStatus.closed:
        return 'Closed';
    }
  }
}

/// Submission Status enum
enum SubmissionStatus {
  notSubmitted,
  submitted,
  late,
  graded,
  returned,
}

extension SubmissionStatusExtension on SubmissionStatus {
  String get displayName {
    switch (this) {
      case SubmissionStatus.notSubmitted:
        return 'Not Submitted';
      case SubmissionStatus.submitted:
        return 'Submitted';
      case SubmissionStatus.late:
        return 'Late';
      case SubmissionStatus.graded:
        return 'Graded';
      case SubmissionStatus.returned:
        return 'Returned';
    }
  }
}

/// Assignment model
class AssignmentModel extends Equatable {
  final String id;
  final String title;
  final String? description;
  final String classId;
  final String className;
  final String subjectId;
  final String subjectName;
  final String teacherId;
  final String teacherName;
  final AssignmentStatus status;
  final DateTime? dueDate;
  final int totalPoints;
  final bool allowLateSubmission;
  final int? latePenaltyPercent;
  final List<String>? attachmentUrls;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final int submissionCount;
  final int gradedCount;

  const AssignmentModel({
    required this.id,
    required this.title,
    this.description,
    required this.classId,
    required this.className,
    required this.subjectId,
    required this.subjectName,
    required this.teacherId,
    required this.teacherName,
    this.status = AssignmentStatus.draft,
    this.dueDate,
    this.totalPoints = 100,
    this.allowLateSubmission = true,
    this.latePenaltyPercent = 10,
    this.attachmentUrls,
    required this.createdAt,
    this.updatedAt,
    this.submissionCount = 0,
    this.gradedCount = 0,
  });

  factory AssignmentModel.fromJson(Map<String, dynamic> json) {
    return AssignmentModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      classId: json['class_id'] as String,
      className: json['class_name'] as String? ?? 'Unknown Class',
      subjectId: json['subject_id'] as String,
      subjectName: json['subject_name'] as String? ?? 'Unknown Subject',
      teacherId: json['teacher_id'] as String,
      teacherName: json['teacher_name'] as String? ?? 'Unknown Teacher',
      status: AssignmentStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => AssignmentStatus.draft,
      ),
      dueDate: json['due_date'] != null
          ? DateTime.parse(json['due_date'] as String)
          : null,
      totalPoints: json['total_points'] as int? ?? 100,
      allowLateSubmission: json['allow_late_submission'] as bool? ?? true,
      latePenaltyPercent: json['late_penalty_percent'] as int?,
      attachmentUrls: json['attachment_urls'] != null
          ? List<String>.from(json['attachment_urls'] as List)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      submissionCount: json['submission_count'] as int? ?? 0,
      gradedCount: json['graded_count'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'class_id': classId,
      'class_name': className,
      'subject_id': subjectId,
      'subject_name': subjectName,
      'teacher_id': teacherId,
      'teacher_name': teacherName,
      'status': status.name,
      'due_date': dueDate?.toIso8601String(),
      'total_points': totalPoints,
      'allow_late_submission': allowLateSubmission,
      'late_penalty_percent': latePenaltyPercent,
      'attachment_urls': attachmentUrls,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'submission_count': submissionCount,
      'graded_count': gradedCount,
    };
  }

  AssignmentModel copyWith({
    String? id,
    String? title,
    String? description,
    String? classId,
    String? className,
    String? subjectId,
    String? subjectName,
    String? teacherId,
    String? teacherName,
    AssignmentStatus? status,
    DateTime? dueDate,
    int? totalPoints,
    bool? allowLateSubmission,
    int? latePenaltyPercent,
    List<String>? attachmentUrls,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? submissionCount,
    int? gradedCount,
  }) {
    return AssignmentModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      classId: classId ?? this.classId,
      className: className ?? this.className,
      subjectId: subjectId ?? this.subjectId,
      subjectName: subjectName ?? this.subjectName,
      teacherId: teacherId ?? this.teacherId,
      teacherName: teacherName ?? this.teacherName,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
      totalPoints: totalPoints ?? this.totalPoints,
      allowLateSubmission: allowLateSubmission ?? this.allowLateSubmission,
      latePenaltyPercent: latePenaltyPercent ?? this.latePenaltyPercent,
      attachmentUrls: attachmentUrls ?? this.attachmentUrls,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      submissionCount: submissionCount ?? this.submissionCount,
      gradedCount: gradedCount ?? this.gradedCount,
    );
  }

  bool get isOverdue =>
      dueDate != null &&
      DateTime.now().isAfter(dueDate!) &&
      status == AssignmentStatus.published;

  String get dueDateFormatted {
    if (dueDate == null) return 'No due date';
    return '${dueDate!.day}/${dueDate!.month}/${dueDate!.year}';
  }

  Duration? get timeRemaining {
    if (dueDate == null) return null;
    return dueDate!.difference(DateTime.now());
  }

  @override
  List<Object?> get props => [
        id,
        title,
        classId,
        subjectId,
        teacherId,
        status,
        dueDate,
        totalPoints,
        createdAt,
      ];
}

/// Submission model
class SubmissionModel extends Equatable {
  final String id;
  final String assignmentId;
  final String studentId;
  final String studentName;
  final SubmissionStatus status;
  final String? content;
  final List<String>? attachmentUrls;
  final DateTime submittedAt;
  final DateTime? gradedAt;
  final int? pointsEarned;
  final String? feedback;
  final String? gradedBy;
  final bool isLate;

  const SubmissionModel({
    required this.id,
    required this.assignmentId,
    required this.studentId,
    required this.studentName,
    this.status = SubmissionStatus.submitted,
    this.content,
    this.attachmentUrls,
    required this.submittedAt,
    this.gradedAt,
    this.pointsEarned,
    this.feedback,
    this.gradedBy,
    this.isLate = false,
  });

  factory SubmissionModel.fromJson(Map<String, dynamic> json) {
    return SubmissionModel(
      id: json['id'] as String,
      assignmentId: json['assignment_id'] as String,
      studentId: json['student_id'] as String,
      studentName: json['student_name'] as String? ?? 'Unknown Student',
      status: SubmissionStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => SubmissionStatus.submitted,
      ),
      content: json['content'] as String?,
      attachmentUrls: json['attachment_urls'] != null
          ? List<String>.from(json['attachment_urls'] as List)
          : null,
      submittedAt: DateTime.parse(json['submitted_at'] as String),
      gradedAt: json['graded_at'] != null
          ? DateTime.parse(json['graded_at'] as String)
          : null,
      pointsEarned: json['points_earned'] as int?,
      feedback: json['feedback'] as String?,
      gradedBy: json['graded_by'] as String?,
      isLate: json['is_late'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'assignment_id': assignmentId,
      'student_id': studentId,
      'student_name': studentName,
      'status': status.name,
      'content': content,
      'attachment_urls': attachmentUrls,
      'submitted_at': submittedAt.toIso8601String(),
      'graded_at': gradedAt?.toIso8601String(),
      'points_earned': pointsEarned,
      'feedback': feedback,
      'graded_by': gradedBy,
      'is_late': isLate,
    };
  }

  SubmissionModel copyWith({
    String? id,
    String? assignmentId,
    String? studentId,
    String? studentName,
    SubmissionStatus? status,
    String? content,
    List<String>? attachmentUrls,
    DateTime? submittedAt,
    DateTime? gradedAt,
    int? pointsEarned,
    String? feedback,
    String? gradedBy,
    bool? isLate,
  }) {
    return SubmissionModel(
      id: id ?? this.id,
      assignmentId: assignmentId ?? this.assignmentId,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      status: status ?? this.status,
      content: content ?? this.content,
      attachmentUrls: attachmentUrls ?? this.attachmentUrls,
      submittedAt: submittedAt ?? this.submittedAt,
      gradedAt: gradedAt ?? this.gradedAt,
      pointsEarned: pointsEarned ?? this.pointsEarned,
      feedback: feedback ?? this.feedback,
      gradedBy: gradedBy ?? this.gradedBy,
      isLate: isLate ?? this.isLate,
    );
  }

  String get submittedDateFormatted {
    return '${submittedAt.day}/${submittedAt.month}/${submittedAt.year} ${submittedAt.hour}:${submittedAt.minute.toString().padLeft(2, '0')}';
  }

  String? get gradeDisplay {
    if (pointsEarned == null) return null;
    return '$pointsEarned pts';
  }

  @override
  List<Object?> get props => [
        id,
        assignmentId,
        studentId,
        status,
        submittedAt,
        pointsEarned,
      ];
}
