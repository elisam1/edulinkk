import 'package:equatable/equatable.dart';
import '../../../data/models/assignment_model.dart';

abstract class AssignmentEvent extends Equatable {
  const AssignmentEvent();

  @override
  List<Object?> get props => [];
}

/// Load assignments
class LoadAssignments extends AssignmentEvent {
  final String? classId;
  final String? teacherId;
  final String? studentId;
  final List<String>? classIds;
  final AssignmentStatus? status;

  const LoadAssignments({
    this.classId,
    this.teacherId,
    this.studentId,
    this.classIds,
    this.status,
  });

  @override
  List<Object?> get props => [classId, teacherId, studentId, classIds, status];
}

/// Load single assignment
class LoadAssignment extends AssignmentEvent {
  final String assignmentId;

  const LoadAssignment({required this.assignmentId});

  @override
  List<Object?> get props => [assignmentId];
}

/// Create assignment
class CreateAssignment extends AssignmentEvent {
  final AssignmentModel assignment;

  const CreateAssignment({required this.assignment});

  @override
  List<Object?> get props => [assignment];
}

/// Update assignment
class UpdateAssignment extends AssignmentEvent {
  final AssignmentModel assignment;

  const UpdateAssignment({required this.assignment});

  @override
  List<Object?> get props => [assignment];
}

/// Delete assignment
class DeleteAssignment extends AssignmentEvent {
  final String assignmentId;

  const DeleteAssignment({required this.assignmentId});

  @override
  List<Object?> get props => [assignmentId];
}

/// Publish assignment
class PublishAssignment extends AssignmentEvent {
  final String assignmentId;

  const PublishAssignment({required this.assignmentId});

  @override
  List<Object?> get props => [assignmentId];
}

/// Close assignment
class CloseAssignment extends AssignmentEvent {
  final String assignmentId;

  const CloseAssignment({required this.assignmentId});

  @override
  List<Object?> get props => [assignmentId];
}

/// Submit assignment
class SubmitAssignment extends AssignmentEvent {
  final String assignmentId;
  final String studentId;
  final String studentName;
  final String? content;
  final List<String>? attachmentUrls;

  const SubmitAssignment({
    required this.assignmentId,
    required this.studentId,
    required this.studentName,
    this.content,
    this.attachmentUrls,
  });

  @override
  List<Object?> get props => [assignmentId, studentId, content];
}

/// Load submissions for an assignment
class LoadSubmissions extends AssignmentEvent {
  final String assignmentId;

  const LoadSubmissions({required this.assignmentId});

  @override
  List<Object?> get props => [assignmentId];
}

/// Load student's submission
class LoadStudentSubmission extends AssignmentEvent {
  final String assignmentId;
  final String studentId;

  const LoadStudentSubmission({
    required this.assignmentId,
    required this.studentId,
  });

  @override
  List<Object?> get props => [assignmentId, studentId];
}

/// Grade submission
class GradeSubmission extends AssignmentEvent {
  final String submissionId;
  final int pointsEarned;
  final String? feedback;
  final String gradedBy;

  const GradeSubmission({
    required this.submissionId,
    required this.pointsEarned,
    this.feedback,
    required this.gradedBy,
  });

  @override
  List<Object?> get props => [submissionId, pointsEarned, feedback, gradedBy];
}

/// Return submission for revision
class ReturnSubmission extends AssignmentEvent {
  final String submissionId;
  final String feedback;

  const ReturnSubmission({
    required this.submissionId,
    required this.feedback,
  });

  @override
  List<Object?> get props => [submissionId, feedback];
}

/// Load assignment statistics
class LoadAssignmentStats extends AssignmentEvent {
  final String assignmentId;

  const LoadAssignmentStats({required this.assignmentId});

  @override
  List<Object?> get props => [assignmentId];
}

/// Subscribe to assignment updates
class SubscribeToAssignments extends AssignmentEvent {
  final String classId;

  const SubscribeToAssignments({required this.classId});

  @override
  List<Object?> get props => [classId];
}

/// Clear state
class ClearAssignmentState extends AssignmentEvent {
  const ClearAssignmentState();
}
