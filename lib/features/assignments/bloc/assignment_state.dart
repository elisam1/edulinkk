import 'package:equatable/equatable.dart';
import '../../../data/models/assignment_model.dart';

enum AssignmentBlocStatus {
  initial,
  loading,
  loaded,
  submitting,
  success,
  failure,
}

class AssignmentState extends Equatable {
  final AssignmentBlocStatus status;
  final List<AssignmentModel> assignments;
  final AssignmentModel? currentAssignment;
  final List<SubmissionModel> submissions;
  final SubmissionModel? currentSubmission;
  final Map<String, dynamic>? stats;
  final String? errorMessage;

  const AssignmentState({
    this.status = AssignmentBlocStatus.initial,
    this.assignments = const [],
    this.currentAssignment,
    this.submissions = const [],
    this.currentSubmission,
    this.stats,
    this.errorMessage,
  });

  AssignmentState copyWith({
    AssignmentBlocStatus? status,
    List<AssignmentModel>? assignments,
    AssignmentModel? currentAssignment,
    List<SubmissionModel>? submissions,
    SubmissionModel? currentSubmission,
    Map<String, dynamic>? stats,
    String? errorMessage,
  }) {
    return AssignmentState(
      status: status ?? this.status,
      assignments: assignments ?? this.assignments,
      currentAssignment: currentAssignment ?? this.currentAssignment,
      submissions: submissions ?? this.submissions,
      currentSubmission: currentSubmission ?? this.currentSubmission,
      stats: stats ?? this.stats,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  /// Get pending assignments (not yet submitted)
  List<AssignmentModel> get pendingAssignments {
    return assignments
        .where((a) => a.status == AssignmentStatus.published && !a.isOverdue)
        .toList();
  }

  /// Get overdue assignments
  List<AssignmentModel> get overdueAssignments {
    return assignments.where((a) => a.isOverdue).toList();
  }

  /// Get draft assignments
  List<AssignmentModel> get draftAssignments {
    return assignments
        .where((a) => a.status == AssignmentStatus.draft)
        .toList();
  }

  /// Get published assignments
  List<AssignmentModel> get publishedAssignments {
    return assignments
        .where((a) => a.status == AssignmentStatus.published)
        .toList();
  }

  /// Get closed assignments
  List<AssignmentModel> get closedAssignments {
    return assignments
        .where((a) => a.status == AssignmentStatus.closed)
        .toList();
  }

  /// Get graded submissions
  List<SubmissionModel> get gradedSubmissions {
    return submissions
        .where((s) => s.status == SubmissionStatus.graded)
        .toList();
  }

  /// Get pending submissions (to be graded)
  List<SubmissionModel> get pendingSubmissions {
    return submissions
        .where((s) =>
            s.status == SubmissionStatus.submitted ||
            s.status == SubmissionStatus.late)
        .toList();
  }

  @override
  List<Object?> get props => [
        status,
        assignments,
        currentAssignment,
        submissions,
        currentSubmission,
        stats,
        errorMessage,
      ];
}
