import 'package:equatable/equatable.dart';
import '../../core/constants/app_constants.dart';

/// User model representing a user in the system
///
/// This model represents all types of users (teachers, students, parents, etc.)
/// The 'role' field determines their permissions and access.
class UserModel extends Equatable {
  final String id;
  final String email;
  final String fullName;
  final String? phoneNumber;
  final String role;
  final String? schoolId;
  final String? districtId;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    this.phoneNumber,
    required this.role,
    this.schoolId,
    this.districtId,
    this.isActive = true,
    required this.createdAt,
    this.updatedAt,
  });

  /// Create UserModel from Supabase JSON
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String,
      phoneNumber: (json['phone'] ?? json['phone_number']) as String?,
      role: json['role'] as String,
      schoolId: json['school_id'] as String?,
      districtId: json['district_id'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  /// Convert UserModel to JSON for Supabase
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'phone_number': phoneNumber,
      'role': role,
      'school_id': schoolId,
      'district_id': districtId,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Permission checks based on role
  bool get isSuperAdmin => role == AppConstants.roleSuperAdmin;
  bool get isDistrictOfficer => role == AppConstants.roleDistrictOfficer;
  bool get isSchoolAdmin => role == AppConstants.roleSchoolAdmin;
  bool get isTeacher => role == AppConstants.roleTeacher;
  bool get isStudent => role == AppConstants.roleStudent;
  bool get isParent => role == AppConstants.roleParent;

  /// Check if user has admin privileges (Super Admin, District Officer, or School Admin)
  bool get hasAdminPrivileges =>
      isSuperAdmin || isDistrictOfficer || isSchoolAdmin;

  /// Check if user can manage attendance
  bool get canManageAttendance => isSuperAdmin || isSchoolAdmin || isTeacher;

  /// Check if user can view attendance
  bool get canViewAttendance => true; // All roles can view attendance

  /// Check if user can manage library
  bool get canManageLibrary => isSuperAdmin || isSchoolAdmin || isTeacher;

  /// Copy with method for immutability
  UserModel copyWith({
    String? id,
    String? email,
    String? fullName,
    String? phoneNumber,
    String? role,
    String? schoolId,
    String? districtId,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role ?? this.role,
      schoolId: schoolId ?? this.schoolId,
      districtId: districtId ?? this.districtId,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        email,
        fullName,
        phoneNumber,
        role,
        schoolId,
        districtId,
        isActive,
        createdAt,
        updatedAt,
      ];
}
