import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/assignment_model.dart';

class AssignmentRepository {
  final SupabaseClient _supabase;

  AssignmentRepository({SupabaseClient? supabaseClient})
      : _supabase = supabaseClient ?? Supabase.instance.client;

  /// Create a new assignment
  Future<AssignmentModel> createAssignment(AssignmentModel assignment) async {
    final data = assignment.toJson();
    data.remove('id');
    data.remove('submission_count');
    data.remove('graded_count');

    final response =
        await _supabase.from('assignments').insert(data).select().single();

    return AssignmentModel.fromJson(response);
  }

  /// Update an assignment
  Future<AssignmentModel> updateAssignment(AssignmentModel assignment) async {
    final data = assignment.toJson();
    data.remove('submission_count');
    data.remove('graded_count');

    final response = await _supabase
        .from('assignments')
        .update(data)
        .eq('id', assignment.id)
        .select()
        .single();

    return AssignmentModel.fromJson(response);
  }

  /// Get assignment by ID
  Future<AssignmentModel?> getAssignmentById(String assignmentId) async {
    final response = await _supabase
        .from('assignments')
        .select()
        .eq('id', assignmentId)
        .maybeSingle();

    if (response == null) return null;
    return AssignmentModel.fromJson(response);
  }

  /// Get assignments for a class
  Future<List<AssignmentModel>> getClassAssignments(
    String classId, {
    AssignmentStatus? status,
  }) async {
    var query = _supabase.from('assignments').select().eq('class_id', classId);

    if (status != null) {
      query = query.eq('status', status.name);
    }

    final response = await query.order('created_at', ascending: false);

    return (response as List)
        .map((json) => AssignmentModel.fromJson(json))
        .toList();
  }

  /// Get assignments created by a teacher
  Future<List<AssignmentModel>> getTeacherAssignments(
    String teacherId, {
    AssignmentStatus? status,
  }) async {
    var query =
        _supabase.from('assignments').select().eq('teacher_id', teacherId);

    if (status != null) {
      query = query.eq('status', status.name);
    }

    final response = await query.order('created_at', ascending: false);

    return (response as List)
        .map((json) => AssignmentModel.fromJson(json))
        .toList();
  }

  /// Get assignments for a student's classes
  Future<List<AssignmentModel>> getStudentAssignments(
    String studentId, {
    List<String>? classIds,
  }) async {
    var query = _supabase
        .from('assignments')
        .select()
        .eq('status', AssignmentStatus.published.name);

    if (classIds != null && classIds.isNotEmpty) {
      query = query.inFilter('class_id', classIds);
    }

    final response = await query.order('due_date', ascending: true);

    return (response as List)
        .map((json) => AssignmentModel.fromJson(json))
        .toList();
  }

  /// Delete an assignment
  Future<void> deleteAssignment(String assignmentId) async {
    // Delete all submissions first
    await _supabase
        .from('submissions')
        .delete()
        .eq('assignment_id', assignmentId);

    // Then delete the assignment
    await _supabase.from('assignments').delete().eq('id', assignmentId);
  }

  /// Publish an assignment
  Future<AssignmentModel> publishAssignment(String assignmentId) async {
    final response = await _supabase
        .from('assignments')
        .update({
          'status': AssignmentStatus.published.name,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', assignmentId)
        .select()
        .single();

    return AssignmentModel.fromJson(response);
  }

  /// Close an assignment
  Future<AssignmentModel> closeAssignment(String assignmentId) async {
    final response = await _supabase
        .from('assignments')
        .update({
          'status': AssignmentStatus.closed.name,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', assignmentId)
        .select()
        .single();

    return AssignmentModel.fromJson(response);
  }

  /// Upload assignment attachment
  Future<String> uploadAttachment(File file, String assignmentId) async {
    final fileName =
        '${assignmentId}_${DateTime.now().millisecondsSinceEpoch}_${file.path.split('/').last}';
    final path = 'assignments/$assignmentId/$fileName';

    await _supabase.storage.from('edulink').upload(path, file);

    final url = _supabase.storage.from('edulink').getPublicUrl(path);
    return url;
  }

  // ============ SUBMISSION METHODS ============

  /// Submit an assignment
  Future<SubmissionModel> submitAssignment({
    required String assignmentId,
    required String studentId,
    required String studentName,
    String? content,
    List<String>? attachmentUrls,
  }) async {
    // Check if already submitted
    final existing = await _supabase
        .from('submissions')
        .select()
        .eq('assignment_id', assignmentId)
        .eq('student_id', studentId)
        .maybeSingle();

    if (existing != null) {
      throw Exception('You have already submitted this assignment');
    }

    // Check if late
    final assignment = await getAssignmentById(assignmentId);
    final isLate = assignment?.dueDate != null &&
        DateTime.now().isAfter(assignment!.dueDate!);

    if (isLate && !(assignment.allowLateSubmission)) {
      throw Exception('Late submissions are not allowed for this assignment');
    }

    final now = DateTime.now().toUtc();
    final data = {
      'assignment_id': assignmentId,
      'student_id': studentId,
      'student_name': studentName,
      'status':
          isLate ? SubmissionStatus.late.name : SubmissionStatus.submitted.name,
      'content': content,
      'attachment_urls': attachmentUrls,
      'submitted_at': now.toIso8601String(),
      'is_late': isLate,
    };

    final response =
        await _supabase.from('submissions').insert(data).select().single();

    return SubmissionModel.fromJson(response);
  }

  /// Update a submission
  Future<SubmissionModel> updateSubmission(SubmissionModel submission) async {
    final response = await _supabase
        .from('submissions')
        .update(submission.toJson())
        .eq('id', submission.id)
        .select()
        .single();

    return SubmissionModel.fromJson(response);
  }

  /// Get submission by ID
  Future<SubmissionModel?> getSubmissionById(String submissionId) async {
    final response = await _supabase
        .from('submissions')
        .select()
        .eq('id', submissionId)
        .maybeSingle();

    if (response == null) return null;
    return SubmissionModel.fromJson(response);
  }

  /// Get student's submission for an assignment
  Future<SubmissionModel?> getStudentSubmission(
    String assignmentId,
    String studentId,
  ) async {
    final response = await _supabase
        .from('submissions')
        .select()
        .eq('assignment_id', assignmentId)
        .eq('student_id', studentId)
        .maybeSingle();

    if (response == null) return null;
    return SubmissionModel.fromJson(response);
  }

  /// Get all submissions for an assignment
  Future<List<SubmissionModel>> getAssignmentSubmissions(
    String assignmentId,
  ) async {
    final response = await _supabase
        .from('submissions')
        .select()
        .eq('assignment_id', assignmentId)
        .order('submitted_at', ascending: false);

    return (response as List)
        .map((json) => SubmissionModel.fromJson(json))
        .toList();
  }

  /// Get all submissions by a student
  Future<List<SubmissionModel>> getStudentSubmissions(String studentId) async {
    final response = await _supabase
        .from('submissions')
        .select()
        .eq('student_id', studentId)
        .order('submitted_at', ascending: false);

    return (response as List)
        .map((json) => SubmissionModel.fromJson(json))
        .toList();
  }

  /// Grade a submission
  Future<SubmissionModel> gradeSubmission({
    required String submissionId,
    required int pointsEarned,
    String? feedback,
    required String gradedBy,
  }) async {
    final now = DateTime.now().toUtc();

    final response = await _supabase
        .from('submissions')
        .update({
          'status': SubmissionStatus.graded.name,
          'points_earned': pointsEarned,
          'feedback': feedback,
          'graded_by': gradedBy,
          'graded_at': now.toIso8601String(),
        })
        .eq('id', submissionId)
        .select()
        .single();

    return SubmissionModel.fromJson(response);
  }

  /// Return a submission for revision
  Future<SubmissionModel> returnSubmission({
    required String submissionId,
    required String feedback,
  }) async {
    final response = await _supabase
        .from('submissions')
        .update({
          'status': SubmissionStatus.returned.name,
          'feedback': feedback,
        })
        .eq('id', submissionId)
        .select()
        .single();

    return SubmissionModel.fromJson(response);
  }

  /// Upload submission attachment
  Future<String> uploadSubmissionAttachment(
    File file,
    String assignmentId,
    String studentId,
  ) async {
    final fileName =
        '${studentId}_${DateTime.now().millisecondsSinceEpoch}_${file.path.split('/').last}';
    final path = 'submissions/$assignmentId/$fileName';

    await _supabase.storage.from('edulink').upload(path, file);

    final url = _supabase.storage.from('edulink').getPublicUrl(path);
    return url;
  }

  /// Get assignment statistics
  Future<Map<String, dynamic>> getAssignmentStats(String assignmentId) async {
    final submissions = await getAssignmentSubmissions(assignmentId);

    int totalSubmissions = submissions.length;
    int gradedCount =
        submissions.where((s) => s.status == SubmissionStatus.graded).length;
    int lateCount = submissions.where((s) => s.isLate).length;

    double? averageScore;
    if (gradedCount > 0) {
      final gradedSubmissions =
          submissions.where((s) => s.pointsEarned != null);
      final totalPoints =
          gradedSubmissions.fold<int>(0, (sum, s) => sum + s.pointsEarned!);
      averageScore = totalPoints / gradedCount;
    }

    return {
      'total_submissions': totalSubmissions,
      'graded_count': gradedCount,
      'pending_count': totalSubmissions - gradedCount,
      'late_count': lateCount,
      'average_score': averageScore,
    };
  }

  /// Subscribe to assignment updates
  Stream<List<AssignmentModel>> subscribeToClassAssignments(String classId) {
    return _supabase
        .from('assignments')
        .stream(primaryKey: ['id'])
        .eq('class_id', classId)
        .order('created_at', ascending: false)
        .map((data) =>
            data.map((json) => AssignmentModel.fromJson(json)).toList());
  }

  /// Subscribe to submission updates
  Stream<List<SubmissionModel>> subscribeToSubmissions(String assignmentId) {
    return _supabase
        .from('submissions')
        .stream(primaryKey: ['id'])
        .eq('assignment_id', assignmentId)
        .order('submitted_at', ascending: false)
        .map((data) =>
            data.map((json) => SubmissionModel.fromJson(json)).toList());
  }
}
