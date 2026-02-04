import 'package:equatable/equatable.dart';

/// Student model
class StudentModel extends Equatable {
  final String id;
  final String studentNumber;
  final String fullName;
  final DateTime dateOfBirth;
  final String gender;
  final String classId;
  final String schoolId;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const StudentModel({
    required this.id,
    required this.studentNumber,
    required this.fullName,
    required this.dateOfBirth,
    required this.gender,
    required this.classId,
    required this.schoolId,
    this.isActive = true,
    required this.createdAt,
    this.updatedAt,
  });

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      id: json['id'] as String,
      studentNumber: json['student_number'] as String,
      fullName: json['full_name'] as String,
      dateOfBirth: DateTime.parse(json['date_of_birth'] as String),
      gender: json['gender'] as String,
      classId: json['class_id'] as String,
      schoolId: json['school_id'] as String,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_number': studentNumber,
      'full_name': fullName,
      'date_of_birth': dateOfBirth.toIso8601String(),
      'gender': gender,
      'class_id': classId,
      'school_id': schoolId,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Calculate age from date of birth
  int get age {
    final now = DateTime.now();
    int age = now.year - dateOfBirth.year;
    if (now.month < dateOfBirth.month ||
        (now.month == dateOfBirth.month && now.day < dateOfBirth.day)) {
      age--;
    }
    return age;
  }

  @override
  List<Object?> get props => [
    id,
    studentNumber,
    fullName,
    dateOfBirth,
    gender,
    classId,
    schoolId,
    isActive,
    createdAt,
    updatedAt,
  ];
}
