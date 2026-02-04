import 'package:equatable/equatable.dart';

/// Parent-Student Link Status
enum LinkStatus {
  pending,
  approved,
  rejected,
}

extension LinkStatusExtension on LinkStatus {
  String get displayName {
    switch (this) {
      case LinkStatus.pending:
        return 'Pending';
      case LinkStatus.approved:
        return 'Approved';
      case LinkStatus.rejected:
        return 'Rejected';
    }
  }
}

/// Relationship Type
enum RelationshipType {
  father,
  mother,
  guardian,
  other,
}

extension RelationshipTypeExtension on RelationshipType {
  String get displayName {
    switch (this) {
      case RelationshipType.father:
        return 'Father';
      case RelationshipType.mother:
        return 'Mother';
      case RelationshipType.guardian:
        return 'Guardian';
      case RelationshipType.other:
        return 'Other';
    }
  }
}

/// Parent-Student Link Model
class ParentStudentLinkModel extends Equatable {
  final String id;
  final String parentId;
  final String parentName;
  final String parentEmail;
  final String parentPhone;
  final String studentId;
  final String studentName;
  final String? studentClass;
  final RelationshipType relationship;
  final LinkStatus status;
  final String? requestedBy;
  final String? approvedBy;
  final DateTime createdAt;
  final DateTime? approvedAt;
  final String? notes;

  const ParentStudentLinkModel({
    required this.id,
    required this.parentId,
    required this.parentName,
    required this.parentEmail,
    required this.parentPhone,
    required this.studentId,
    required this.studentName,
    this.studentClass,
    required this.relationship,
    this.status = LinkStatus.pending,
    this.requestedBy,
    this.approvedBy,
    required this.createdAt,
    this.approvedAt,
    this.notes,
  });

  factory ParentStudentLinkModel.fromJson(Map<String, dynamic> json) {
    return ParentStudentLinkModel(
      id: json['id'] as String,
      parentId: json['parent_id'] as String,
      parentName: json['parent_name'] as String? ?? 'Unknown',
      parentEmail: json['parent_email'] as String? ?? '',
      parentPhone: json['parent_phone'] as String? ?? '',
      studentId: json['student_id'] as String,
      studentName: json['student_name'] as String? ?? 'Unknown',
      studentClass: json['student_class'] as String?,
      relationship: RelationshipType.values.firstWhere(
        (e) => e.name == json['relationship'],
        orElse: () => RelationshipType.guardian,
      ),
      status: LinkStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => LinkStatus.pending,
      ),
      requestedBy: json['requested_by'] as String?,
      approvedBy: json['approved_by'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      approvedAt: json['approved_at'] != null
          ? DateTime.parse(json['approved_at'] as String)
          : null,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'parent_id': parentId,
      'parent_name': parentName,
      'parent_email': parentEmail,
      'parent_phone': parentPhone,
      'student_id': studentId,
      'student_name': studentName,
      'student_class': studentClass,
      'relationship': relationship.name,
      'status': status.name,
      'requested_by': requestedBy,
      'approved_by': approvedBy,
      'created_at': createdAt.toIso8601String(),
      'approved_at': approvedAt?.toIso8601String(),
      'notes': notes,
    };
  }

  ParentStudentLinkModel copyWith({
    String? id,
    String? parentId,
    String? parentName,
    String? parentEmail,
    String? parentPhone,
    String? studentId,
    String? studentName,
    String? studentClass,
    RelationshipType? relationship,
    LinkStatus? status,
    String? requestedBy,
    String? approvedBy,
    DateTime? createdAt,
    DateTime? approvedAt,
    String? notes,
  }) {
    return ParentStudentLinkModel(
      id: id ?? this.id,
      parentId: parentId ?? this.parentId,
      parentName: parentName ?? this.parentName,
      parentEmail: parentEmail ?? this.parentEmail,
      parentPhone: parentPhone ?? this.parentPhone,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      studentClass: studentClass ?? this.studentClass,
      relationship: relationship ?? this.relationship,
      status: status ?? this.status,
      requestedBy: requestedBy ?? this.requestedBy,
      approvedBy: approvedBy ?? this.approvedBy,
      createdAt: createdAt ?? this.createdAt,
      approvedAt: approvedAt ?? this.approvedAt,
      notes: notes ?? this.notes,
    );
  }

  bool get isPending => status == LinkStatus.pending;
  bool get isApproved => status == LinkStatus.approved;

  @override
  List<Object?> get props => [
        id,
        parentId,
        studentId,
        relationship,
        status,
        createdAt,
      ];
}

/// Student Info Model (for linking)
class StudentInfoModel extends Equatable {
  final String id;
  final String name;
  final String? email;
  final String? className;
  final String? admissionNumber;
  final String? photoUrl;
  final DateTime? dateOfBirth;
  final String? gender;

  const StudentInfoModel({
    required this.id,
    required this.name,
    this.email,
    this.className,
    this.admissionNumber,
    this.photoUrl,
    this.dateOfBirth,
    this.gender,
  });

  factory StudentInfoModel.fromJson(Map<String, dynamic> json) {
    return StudentInfoModel(
      id: json['id'] as String,
      name: json['name'] as String? ??
          '${json['first_name'] ?? ''} ${json['last_name'] ?? ''}'.trim(),
      email: json['email'] as String?,
      className: json['class_name'] as String?,
      admissionNumber: json['admission_number'] as String?,
      photoUrl: json['photo_url'] as String?,
      dateOfBirth: json['date_of_birth'] != null
          ? DateTime.parse(json['date_of_birth'] as String)
          : null,
      gender: json['gender'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'class_name': className,
      'admission_number': admissionNumber,
      'photo_url': photoUrl,
      'date_of_birth': dateOfBirth?.toIso8601String(),
      'gender': gender,
    };
  }

  String get initials {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  @override
  List<Object?> get props => [id, name, className, admissionNumber];
}
