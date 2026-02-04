/// Application-wide constants
///
/// Contains all constant values used throughout the app
class AppConstants {
  // User Roles
  static const String roleSuperAdmin = 'super_admin';
  static const String roleDistrictOfficer = 'district_officer';
  static const String roleSchoolAdmin = 'school_admin';
  static const String roleTeacher = 'teacher';
  static const String roleStudent = 'student';
  static const String roleParent = 'parent';

  // List of all roles for easy iteration
  static const List<String> allRoles = [
    roleSuperAdmin,
    roleDistrictOfficer,
    roleSchoolAdmin,
    roleTeacher,
    roleStudent,
    roleParent,
  ];

  // Attendance Status
  static const String attendancePresent = 'present';
  static const String attendanceAbsent = 'absent';
  static const String attendanceLate = 'late';
  static const String attendanceExcused = 'excused';

  // School Types
  static const String schoolTypePrimary = 'primary';
  static const String schoolTypeJuniorHigh = 'junior_high';
  static const String schoolTypeSeniorHigh = 'senior_high';

  // Gender
  static const String genderMale = 'male';
  static const String genderFemale = 'female';
  static const String genderOther = 'other';

  // Storage Keys (SharedPreferences & Hive)
  static const String keyUserRole = 'user_role';
  static const String keyUserId = 'user_id';
  static const String keySchoolId = 'school_id';
  static const String keyLastSync = 'last_sync';
  static const String keyThemeMode = 'theme_mode';

  // Hive Box Names
  static const String hiveBoxUsers = 'users_box';
  static const String hiveBoxStudents = 'students_box';
  static const String hiveBoxAttendance = 'attendance_box';
  static const String hiveBoxLibrary = 'library_box';
  static const String hiveBoxSettings = 'settings_box';

  // Route Names
  static const String routeSplash = '/';
  static const String routeLogin = '/login';
  static const String routeDashboard = '/dashboard';
  static const String routeAttendance = '/attendance';
  static const String routeLibrary = '/library';
  static const String routeProfile = '/profile';
  static const String routeMessages = '/messages';
  static const String routeQuizzes = '/quizzes';

  // Date Formats
  static const String dateFormatDisplay = 'MMM dd, yyyy';
  static const String dateFormatApi = 'yyyy-MM-dd';
  static const String dateTimeFormatDisplay = 'MMM dd, yyyy HH:mm';

  // Error Messages
  static const String errorNoInternet =
      'No internet connection. Working in offline mode.';
  static const String errorGeneric = 'Something went wrong. Please try again.';
  static const String errorUnauthorized =
      'You are not authorized to perform this action.';
  static const String errorSessionExpired =
      'Your session has expired. Please login again.';

  // Success Messages
  static const String successAttendanceRecorded =
      'Attendance recorded successfully';
  static const String successProfileUpdated = 'Profile updated successfully';
  static const String successDataSynced = 'Data synced successfully';
}
