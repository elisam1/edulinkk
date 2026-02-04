/// Database table and column name constants
///
/// Keep all database-related string constants here to avoid typos
/// and make refactoring easier.
class DbConstants {
  // Table Names
  static const String usersTable = 'profiles';
  static const String schoolsTable = 'schools';
  static const String districtsTable = 'districts';
  static const String studentsTable = 'students';
  static const String classesTable = 'classes';
  static const String attendanceTable = 'attendance';
  static const String libraryResourcesTable = 'library_resources';
  static const String parentStudentTable = 'parent_student';
  static const String teacherClassTable = 'teacher_class';

  // Common Column Names
  static const String id = 'id';
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
  static const String deletedAt = 'deleted_at';

  // User Columns
  static const String email = 'email';
  static const String fullName = 'full_name';
  static const String phoneNumber = 'phone_number';
  static const String role = 'role';
  static const String schoolId = 'school_id';
  static const String districtId = 'district_id';
  static const String isActive = 'is_active';

  // School Columns
  static const String schoolName = 'name';
  static const String schoolCode = 'code';
  static const String schoolAddress = 'address';
  static const String schoolType = 'type';

  // Student Columns
  static const String studentNumber = 'student_number';
  static const String dateOfBirth = 'date_of_birth';
  static const String gender = 'gender';
  static const String classId = 'class_id';

  // Attendance Columns
  static const String studentId = 'student_id';
  static const String date = 'date';
  static const String status = 'status';
  static const String remarks = 'remarks';
  static const String recordedBy = 'recorded_by';
}
