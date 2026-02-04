import 'package:equatable/equatable.dart';

/// Class model
class ClassModel extends Equatable {
  final String id;
  final String schoolId;
  final String name;
  final int? gradeLevel;
  final String? section;
  final String? classTeacherId;
  final String academicYear;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;

  // Joined data
  final String? schoolName;
  final String? classTeacherName;
  final int? totalStudents;

  const ClassModel({
    required this.id,
    required this.schoolId,
    required this.name,
    this.gradeLevel,
    this.section,
    this.classTeacherId,
    required this.academicYear,
    this.isActive = true,
    required this.createdAt,
    this.updatedAt,
    this.schoolName,
    this.classTeacherName,
    this.totalStudents,
  });

  factory ClassModel.fromJson(Map<String, dynamic> json) {
    final school = json['school'] as Map<String, dynamic>?;
    final teacher = json['class_teacher'] as Map<String, dynamic>?;

    return ClassModel(
      id: json['id'] as String,
      schoolId: json['school_id'] as String,
      name: json['name'] as String,
      gradeLevel: json['grade_level'] as int?,
      section: json['section'] as String?,
      classTeacherId: json['class_teacher_id'] as String?,
      academicYear: json['academic_year'] as String,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      schoolName: school?['name'] as String? ?? json['school_name'] as String?,
      classTeacherName: teacher?['full_name'] as String? ??
          json['class_teacher_name'] as String?,
      totalStudents: json['total_students'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'school_id': schoolId,
      'name': name,
      'grade_level': gradeLevel,
      'section': section,
      'class_teacher_id': classTeacherId,
      'academic_year': academicYear,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'school_name': schoolName,
      'class_teacher_name': classTeacherName,
      'total_students': totalStudents,
    };
  }

  ClassModel copyWith({
    String? id,
    String? schoolId,
    String? name,
    int? gradeLevel,
    String? section,
    String? classTeacherId,
    String? academicYear,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? schoolName,
    String? classTeacherName,
    int? totalStudents,
  }) {
    return ClassModel(
      id: id ?? this.id,
      schoolId: schoolId ?? this.schoolId,
      name: name ?? this.name,
      gradeLevel: gradeLevel ?? this.gradeLevel,
      section: section ?? this.section,
      classTeacherId: classTeacherId ?? this.classTeacherId,
      academicYear: academicYear ?? this.academicYear,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      schoolName: schoolName ?? this.schoolName,
      classTeacherName: classTeacherName ?? this.classTeacherName,
      totalStudents: totalStudents ?? this.totalStudents,
    );
  }

  /// Get display name (e.g., "Class 5A" or "Grade 5 Section A")
  String get displayName {
    if (section != null && gradeLevel != null) {
      return 'Grade $gradeLevel $section';
    }
    return name;
  }

  @override
  List<Object?> get props => [
        id,
        schoolId,
        name,
        gradeLevel,
        section,
        classTeacherId,
        academicYear,
        isActive,
        createdAt,
        updatedAt,
        schoolName,
        classTeacherName,
        totalStudents,
      ];
}
