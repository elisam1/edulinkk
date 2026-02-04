import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/parent_link_model.dart';

class ParentLinkRepository {
  final SupabaseClient _supabase;

  ParentLinkRepository({SupabaseClient? supabaseClient})
      : _supabase = supabaseClient ?? Supabase.instance.client;

  /// Request to link parent to student
  Future<ParentStudentLinkModel> requestLink({
    required String parentId,
    required String parentName,
    required String parentEmail,
    required String parentPhone,
    required String studentId,
    required String studentName,
    String? studentClass,
    required RelationshipType relationship,
    String? notes,
  }) async {
    final now = DateTime.now().toUtc();

    final data = {
      'parent_id': parentId,
      'parent_name': parentName,
      'parent_email': parentEmail,
      'parent_phone': parentPhone,
      'student_id': studentId,
      'student_name': studentName,
      'student_class': studentClass,
      'relationship': relationship.name,
      'status': LinkStatus.pending.name,
      'requested_by': parentId,
      'created_at': now.toIso8601String(),
    };

    if (notes != null && notes.isNotEmpty) {
      data['notes'] = notes;
    }

    final response = await _supabase
        .from('parent_student_links')
        .insert(data)
        .select()
        .single();

    return ParentStudentLinkModel.fromJson(response);
  }

  /// Approve a link request
  Future<ParentStudentLinkModel> approveLink({
    required String linkId,
    required String approvedBy,
  }) async {
    final now = DateTime.now().toUtc();

    final response = await _supabase
        .from('parent_student_links')
        .update({
          'status': LinkStatus.approved.name,
          'approved_by': approvedBy,
          'approved_at': now.toIso8601String(),
        })
        .eq('id', linkId)
        .select()
        .single();

    return ParentStudentLinkModel.fromJson(response);
  }

  /// Reject a link request
  Future<ParentStudentLinkModel> rejectLink({
    required String linkId,
    required String rejectedBy,
    String? reason,
  }) async {
    final response = await _supabase
        .from('parent_student_links')
        .update({
          'status': LinkStatus.rejected.name,
          'approved_by': rejectedBy,
          'notes': reason,
        })
        .eq('id', linkId)
        .select()
        .single();

    return ParentStudentLinkModel.fromJson(response);
  }

  /// Remove a link
  Future<void> removeLink(String linkId) async {
    await _supabase.from('parent_student_links').delete().eq('id', linkId);
  }

  /// Get links for a parent
  Future<List<ParentStudentLinkModel>> getParentLinks(String parentId) async {
    final response = await _supabase
        .from('parent_student_links')
        .select()
        .eq('parent_id', parentId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => ParentStudentLinkModel.fromJson(json))
        .toList();
  }

  /// Get approved children for a parent
  Future<List<ParentStudentLinkModel>> getApprovedChildren(
      String parentId) async {
    final response = await _supabase
        .from('parent_student_links')
        .select()
        .eq('parent_id', parentId)
        .eq('status', LinkStatus.approved.name)
        .order('student_name');

    return (response as List)
        .map((json) => ParentStudentLinkModel.fromJson(json))
        .toList();
  }

  /// Get links for a student
  Future<List<ParentStudentLinkModel>> getStudentLinks(String studentId) async {
    final response = await _supabase
        .from('parent_student_links')
        .select()
        .eq('student_id', studentId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => ParentStudentLinkModel.fromJson(json))
        .toList();
  }

  /// Get pending link requests (for admin)
  Future<List<ParentStudentLinkModel>> getPendingRequests({
    String? schoolId,
  }) async {
    final response = await _supabase
        .from('parent_student_links')
        .select()
        .eq('status', LinkStatus.pending.name)
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => ParentStudentLinkModel.fromJson(json))
        .toList();
  }

  /// Get all links (for admin)
  Future<List<ParentStudentLinkModel>> getAllLinks({
    LinkStatus? status,
    int limit = 50,
    int offset = 0,
  }) async {
    var query = _supabase.from('parent_student_links').select();

    if (status != null) {
      query = query.eq('status', status.name);
    }

    final response = await query
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);

    return (response as List)
        .map((json) => ParentStudentLinkModel.fromJson(json))
        .toList();
  }

  /// Search students for linking
  Future<List<StudentInfoModel>> searchStudents(String query) async {
    final response = await _supabase
        .from('users')
        .select()
        .eq('role', 'student')
        .or('name.ilike.%$query%,admission_number.ilike.%$query%,email.ilike.%$query%')
        .limit(20);

    return (response as List)
        .map((json) => StudentInfoModel.fromJson(json))
        .toList();
  }

  /// Get student by admission number
  Future<StudentInfoModel?> getStudentByAdmissionNumber(
      String admissionNumber) async {
    final response = await _supabase
        .from('users')
        .select()
        .eq('role', 'student')
        .eq('admission_number', admissionNumber)
        .maybeSingle();

    if (response == null) return null;
    return StudentInfoModel.fromJson(response);
  }

  /// Get student details
  Future<StudentInfoModel?> getStudentDetails(String studentId) async {
    final response = await _supabase
        .from('users')
        .select()
        .eq('id', studentId)
        .maybeSingle();

    if (response == null) return null;
    return StudentInfoModel.fromJson(response);
  }

  /// Check if link already exists
  Future<bool> linkExists(String parentId, String studentId) async {
    final response = await _supabase
        .from('parent_student_links')
        .select('id')
        .eq('parent_id', parentId)
        .eq('student_id', studentId)
        .neq('status', LinkStatus.rejected.name)
        .maybeSingle();

    return response != null;
  }

  /// Get link statistics
  Future<Map<String, int>> getLinkStats() async {
    final allLinks =
        await _supabase.from('parent_student_links').select('status');

    Map<String, int> stats = {
      'total': allLinks.length,
      'pending': 0,
      'approved': 0,
      'rejected': 0,
    };

    for (var link in allLinks) {
      final status = link['status'] as String;
      stats[status] = (stats[status] ?? 0) + 1;
    }

    return stats;
  }

  /// Subscribe to parent's links
  Stream<List<ParentStudentLinkModel>> subscribeToParentLinks(String parentId) {
    return _supabase
        .from('parent_student_links')
        .stream(primaryKey: ['id'])
        .eq('parent_id', parentId)
        .order('created_at', ascending: false)
        .map((data) =>
            data.map((json) => ParentStudentLinkModel.fromJson(json)).toList());
  }

  /// Subscribe to pending requests (for admin)
  Stream<List<ParentStudentLinkModel>> subscribeToPendingRequests() {
    return _supabase
        .from('parent_student_links')
        .stream(primaryKey: ['id'])
        .eq('status', LinkStatus.pending.name)
        .order('created_at', ascending: false)
        .map((data) =>
            data.map((json) => ParentStudentLinkModel.fromJson(json)).toList());
  }
}
