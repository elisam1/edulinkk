import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/assignment_repository.dart';
import 'assignment_event.dart';
import 'assignment_state.dart';

class AssignmentBloc extends Bloc<AssignmentEvent, AssignmentState> {
  final AssignmentRepository _assignmentRepository;
  StreamSubscription? _assignmentSubscription;

  AssignmentBloc({
    AssignmentRepository? assignmentRepository,
  })  : _assignmentRepository = assignmentRepository ?? AssignmentRepository(),
        super(const AssignmentState()) {
    on<LoadAssignments>(_onLoadAssignments);
    on<LoadAssignment>(_onLoadAssignment);
    on<CreateAssignment>(_onCreateAssignment);
    on<UpdateAssignment>(_onUpdateAssignment);
    on<DeleteAssignment>(_onDeleteAssignment);
    on<PublishAssignment>(_onPublishAssignment);
    on<CloseAssignment>(_onCloseAssignment);
    on<SubmitAssignment>(_onSubmitAssignment);
    on<LoadSubmissions>(_onLoadSubmissions);
    on<LoadStudentSubmission>(_onLoadStudentSubmission);
    on<GradeSubmission>(_onGradeSubmission);
    on<ReturnSubmission>(_onReturnSubmission);
    on<LoadAssignmentStats>(_onLoadAssignmentStats);
    on<SubscribeToAssignments>(_onSubscribeToAssignments);
    on<ClearAssignmentState>(_onClearAssignmentState);
  }

  Future<void> _onLoadAssignments(
    LoadAssignments event,
    Emitter<AssignmentState> emit,
  ) async {
    emit(state.copyWith(status: AssignmentBlocStatus.loading));

    try {
      List<dynamic> assignments;

      if (event.classId != null) {
        assignments = await _assignmentRepository.getClassAssignments(
          event.classId!,
          status: event.status,
        );
      } else if (event.teacherId != null) {
        assignments = await _assignmentRepository.getTeacherAssignments(
          event.teacherId!,
          status: event.status,
        );
      } else if (event.studentId != null) {
        assignments = await _assignmentRepository.getStudentAssignments(
          event.studentId!,
          classIds: event.classIds,
        );
      } else {
        assignments = [];
      }

      emit(state.copyWith(
        status: AssignmentBlocStatus.loaded,
        assignments: assignments.cast(),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AssignmentBlocStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onLoadAssignment(
    LoadAssignment event,
    Emitter<AssignmentState> emit,
  ) async {
    emit(state.copyWith(status: AssignmentBlocStatus.loading));

    try {
      final assignment =
          await _assignmentRepository.getAssignmentById(event.assignmentId);

      emit(state.copyWith(
        status: AssignmentBlocStatus.loaded,
        currentAssignment: assignment,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AssignmentBlocStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onCreateAssignment(
    CreateAssignment event,
    Emitter<AssignmentState> emit,
  ) async {
    emit(state.copyWith(status: AssignmentBlocStatus.submitting));

    try {
      final assignment =
          await _assignmentRepository.createAssignment(event.assignment);

      final updatedAssignments = [assignment, ...state.assignments];

      emit(state.copyWith(
        status: AssignmentBlocStatus.success,
        assignments: updatedAssignments,
        currentAssignment: assignment,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AssignmentBlocStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onUpdateAssignment(
    UpdateAssignment event,
    Emitter<AssignmentState> emit,
  ) async {
    emit(state.copyWith(status: AssignmentBlocStatus.submitting));

    try {
      final assignment =
          await _assignmentRepository.updateAssignment(event.assignment);

      final updatedAssignments = state.assignments.map((a) {
        return a.id == assignment.id ? assignment : a;
      }).toList();

      emit(state.copyWith(
        status: AssignmentBlocStatus.success,
        assignments: updatedAssignments,
        currentAssignment: assignment,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AssignmentBlocStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onDeleteAssignment(
    DeleteAssignment event,
    Emitter<AssignmentState> emit,
  ) async {
    emit(state.copyWith(status: AssignmentBlocStatus.submitting));

    try {
      await _assignmentRepository.deleteAssignment(event.assignmentId);

      final updatedAssignments =
          state.assignments.where((a) => a.id != event.assignmentId).toList();

      emit(state.copyWith(
        status: AssignmentBlocStatus.success,
        assignments: updatedAssignments,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AssignmentBlocStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onPublishAssignment(
    PublishAssignment event,
    Emitter<AssignmentState> emit,
  ) async {
    emit(state.copyWith(status: AssignmentBlocStatus.submitting));

    try {
      final assignment =
          await _assignmentRepository.publishAssignment(event.assignmentId);

      final updatedAssignments = state.assignments.map((a) {
        return a.id == assignment.id ? assignment : a;
      }).toList();

      emit(state.copyWith(
        status: AssignmentBlocStatus.success,
        assignments: updatedAssignments,
        currentAssignment: assignment,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AssignmentBlocStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onCloseAssignment(
    CloseAssignment event,
    Emitter<AssignmentState> emit,
  ) async {
    emit(state.copyWith(status: AssignmentBlocStatus.submitting));

    try {
      final assignment =
          await _assignmentRepository.closeAssignment(event.assignmentId);

      final updatedAssignments = state.assignments.map((a) {
        return a.id == assignment.id ? assignment : a;
      }).toList();

      emit(state.copyWith(
        status: AssignmentBlocStatus.success,
        assignments: updatedAssignments,
        currentAssignment: assignment,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AssignmentBlocStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onSubmitAssignment(
    SubmitAssignment event,
    Emitter<AssignmentState> emit,
  ) async {
    emit(state.copyWith(status: AssignmentBlocStatus.submitting));

    try {
      final submission = await _assignmentRepository.submitAssignment(
        assignmentId: event.assignmentId,
        studentId: event.studentId,
        studentName: event.studentName,
        content: event.content,
        attachmentUrls: event.attachmentUrls,
      );

      emit(state.copyWith(
        status: AssignmentBlocStatus.success,
        currentSubmission: submission,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AssignmentBlocStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onLoadSubmissions(
    LoadSubmissions event,
    Emitter<AssignmentState> emit,
  ) async {
    emit(state.copyWith(status: AssignmentBlocStatus.loading));

    try {
      final submissions = await _assignmentRepository
          .getAssignmentSubmissions(event.assignmentId);

      emit(state.copyWith(
        status: AssignmentBlocStatus.loaded,
        submissions: submissions,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AssignmentBlocStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onLoadStudentSubmission(
    LoadStudentSubmission event,
    Emitter<AssignmentState> emit,
  ) async {
    try {
      final submission = await _assignmentRepository.getStudentSubmission(
        event.assignmentId,
        event.studentId,
      );

      emit(state.copyWith(currentSubmission: submission));
    } catch (e) {
      emit(state.copyWith(
        status: AssignmentBlocStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onGradeSubmission(
    GradeSubmission event,
    Emitter<AssignmentState> emit,
  ) async {
    emit(state.copyWith(status: AssignmentBlocStatus.submitting));

    try {
      final submission = await _assignmentRepository.gradeSubmission(
        submissionId: event.submissionId,
        pointsEarned: event.pointsEarned,
        feedback: event.feedback,
        gradedBy: event.gradedBy,
      );

      final updatedSubmissions = state.submissions.map((s) {
        return s.id == submission.id ? submission : s;
      }).toList();

      emit(state.copyWith(
        status: AssignmentBlocStatus.success,
        submissions: updatedSubmissions,
        currentSubmission: submission,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AssignmentBlocStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onReturnSubmission(
    ReturnSubmission event,
    Emitter<AssignmentState> emit,
  ) async {
    emit(state.copyWith(status: AssignmentBlocStatus.submitting));

    try {
      final submission = await _assignmentRepository.returnSubmission(
        submissionId: event.submissionId,
        feedback: event.feedback,
      );

      final updatedSubmissions = state.submissions.map((s) {
        return s.id == submission.id ? submission : s;
      }).toList();

      emit(state.copyWith(
        status: AssignmentBlocStatus.success,
        submissions: updatedSubmissions,
        currentSubmission: submission,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AssignmentBlocStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onLoadAssignmentStats(
    LoadAssignmentStats event,
    Emitter<AssignmentState> emit,
  ) async {
    try {
      final stats =
          await _assignmentRepository.getAssignmentStats(event.assignmentId);

      emit(state.copyWith(stats: stats));
    } catch (e) {
      emit(state.copyWith(
        status: AssignmentBlocStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onSubscribeToAssignments(
    SubscribeToAssignments event,
    Emitter<AssignmentState> emit,
  ) async {
    await _assignmentSubscription?.cancel();

    _assignmentSubscription = _assignmentRepository
        .subscribeToClassAssignments(event.classId)
        .listen((assignments) {
      emit(state.copyWith(
        status: AssignmentBlocStatus.loaded,
        assignments: assignments,
      ));
    });
  }

  void _onClearAssignmentState(
    ClearAssignmentState event,
    Emitter<AssignmentState> emit,
  ) {
    emit(const AssignmentState());
  }

  @override
  Future<void> close() {
    _assignmentSubscription?.cancel();
    return super.close();
  }
}
