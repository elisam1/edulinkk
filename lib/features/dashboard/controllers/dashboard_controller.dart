import 'package:flutter/material.dart';
import '../../../core/theme/modern_theme.dart';
import '../../../data/repositories/dashboard_repository.dart';

/// Controller for managing dashboard state and data
class DashboardController extends ChangeNotifier {
  final DashboardRepository _repository = DashboardRepository();

  // Navigation state
  int _selectedIndex = 0;
  int get selectedIndex => _selectedIndex;
  set selectedIndex(int value) {
    _selectedIndex = value;
    notifyListeners();
  }

  // Loaded data
  List<Map<String, dynamic>> _parentChildren = [];
  List<Map<String, dynamic>> _teacherClasses = [];
  List<Map<String, dynamic>> _classStudents = [];
  bool _isLoading = true;
  String? _loadedClassId;

  // Attendance state
  String? _selectedAttendanceClassId;
  Map<String, String> _attendanceStatus = {};

  // Getters
  List<Map<String, dynamic>> get parentChildren => _parentChildren;
  List<Map<String, dynamic>> get teacherClasses => _teacherClasses;
  List<Map<String, dynamic>> get classStudents => _classStudents;
  bool get isLoading => _isLoading;
  String? get loadedClassId => _loadedClassId;
  String? get selectedAttendanceClassId => _selectedAttendanceClassId;
  Map<String, String> get attendanceStatus => _attendanceStatus;

  /// Load data based on user role
  Future<void> loadDataForRole(String role, String userId) async {
    if (!_isLoading) return;

    try {
      if (role == 'parent') {
        final children = await _repository.getParentChildren(userId);
        _parentChildren = children;
        _isLoading = false;
        notifyListeners();
      } else if (role == 'teacher') {
        final classes = await _repository.getTeacherClasses(userId);
        _teacherClasses = classes
            .map((c) => {
                  'id': c.id,
                  'name':
                      '${c.name}${c.section != null ? ' - ${c.section}' : ''}',
                })
            .toList();
        _isLoading = false;
        notifyListeners();
      } else {
        _isLoading = false;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading dashboard data: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load students for a specific class
  Future<void> loadClassStudents(String classId) async {
    if (_loadedClassId == classId) return;

    try {
      final students = await _repository.getStudentsByClass(classId);
      _classStudents = students
          .map((s) => {
                'id': s.id,
                'name': s.fullName,
                'rollNo': s.studentNumber,
              })
          .toList();
      _loadedClassId = classId;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading class students: $e');
    }
  }

  /// Set selected attendance class
  void setSelectedAttendanceClass(String? classId) {
    _selectedAttendanceClassId = classId;
    _attendanceStatus = {};

    if (classId != null) {
      final students = getClassStudentsForAttendance(classId);
      for (final student in students) {
        _attendanceStatus[student['id'] as String] = 'present';
      }
    }
    notifyListeners();
  }

  /// Update attendance status for a student
  void updateAttendanceStatus(String studentId, String status) {
    _attendanceStatus[studentId] = status;
    notifyListeners();
  }

  /// Mark all students with a specific status
  void markAllAttendance(String status) {
    for (final key in _attendanceStatus.keys) {
      _attendanceStatus[key] = status;
    }
    notifyListeners();
  }

  /// Get navigation items based on role
  List<Map<String, dynamic>> getNavItems(String role) {
    switch (role) {
      case 'teacher':
        return [
          {'icon': Icons.dashboard_rounded, 'label': 'Dashboard'},
          {'icon': Icons.fact_check_outlined, 'label': 'Attendance'},
          {'icon': Icons.menu_book_rounded, 'label': 'Library'},
          {'icon': Icons.assessment_rounded, 'label': 'Report Card'},
          {'icon': Icons.quiz_outlined, 'label': 'Quiz', 'badge': '2'},
          {'icon': Icons.message_outlined, 'label': 'Messages'},
          {'icon': Icons.settings_outlined, 'label': 'Settings'},
        ];
      case 'student':
        return [
          {'icon': Icons.dashboard_rounded, 'label': 'Dashboard'},
          {'icon': Icons.menu_book_rounded, 'label': 'Library'},
          {'icon': Icons.calendar_today_outlined, 'label': 'Schedule'},
          {'icon': Icons.quiz_outlined, 'label': 'Quizzes'},
          {'icon': Icons.emoji_events_outlined, 'label': 'Achievements'},
          {'icon': Icons.settings_outlined, 'label': 'Settings'},
        ];
      case 'parent':
        return [
          {'icon': Icons.dashboard_rounded, 'label': 'Dashboard'},
          {'icon': Icons.child_care_outlined, 'label': 'My Children'},
          {'icon': Icons.fact_check_outlined, 'label': 'Attendance'},
          {'icon': Icons.assessment_rounded, 'label': 'Report Card'},
          {'icon': Icons.message_outlined, 'label': 'Messages', 'badge': '3'},
          {'icon': Icons.settings_outlined, 'label': 'Settings'},
        ];
      case 'school_admin':
        return [
          {'icon': Icons.dashboard_rounded, 'label': 'Dashboard'},
          {'icon': Icons.people_outlined, 'label': 'Teachers'},
          {'icon': Icons.school_outlined, 'label': 'Students'},
          {'icon': Icons.analytics_outlined, 'label': 'Analytics'},
          {'icon': Icons.menu_book_rounded, 'label': 'Library'},
          {'icon': Icons.settings_outlined, 'label': 'Settings'},
        ];
      case 'district_officer':
        return [
          {'icon': Icons.dashboard_rounded, 'label': 'Dashboard'},
          {'icon': Icons.location_city_outlined, 'label': 'Schools'},
          {'icon': Icons.analytics_outlined, 'label': 'Reports'},
          {'icon': Icons.quiz_outlined, 'label': 'Competitions'},
          {'icon': Icons.settings_outlined, 'label': 'Settings'},
        ];
      case 'super_admin':
        return [
          {'icon': Icons.dashboard_rounded, 'label': 'Dashboard'},
          {'icon': Icons.map_outlined, 'label': 'Districts'},
          {'icon': Icons.location_city_outlined, 'label': 'Schools'},
          {'icon': Icons.people_outlined, 'label': 'Users'},
          {'icon': Icons.analytics_outlined, 'label': 'Analytics'},
          {'icon': Icons.settings_outlined, 'label': 'Settings'},
        ];
      default:
        return [
          {'icon': Icons.dashboard_rounded, 'label': 'Dashboard'},
          {'icon': Icons.settings_outlined, 'label': 'Settings'},
        ];
    }
  }

  /// Get stats for role
  List<Map<String, dynamic>> getStatsForRole(String role) {
    switch (role) {
      case 'teacher':
        return [
          {
            'title': 'My Classes',
            'value': '6',
            'icon': Icons.class_outlined,
            'color': ModernTheme.primaryBlue,
            'trend': null
          },
          {
            'title': 'Students',
            'value': '187',
            'icon': Icons.people_outlined,
            'color': ModernTheme.accentTeal,
            'trend': '+12'
          },
          {
            'title': 'Attendance',
            'value': '94%',
            'icon': Icons.fact_check_outlined,
            'color': ModernTheme.success,
            'trend': '+2%'
          },
          {
            'title': 'Pending',
            'value': '8',
            'icon': Icons.assignment_outlined,
            'color': ModernTheme.warning,
            'trend': null
          },
        ];
      case 'student':
        return [
          {
            'title': 'My Courses',
            'value': '8',
            'icon': Icons.menu_book_outlined,
            'color': ModernTheme.primaryBlue,
            'trend': null
          },
          {
            'title': 'Attendance',
            'value': '96%',
            'icon': Icons.fact_check_outlined,
            'color': ModernTheme.success,
            'trend': '+1%'
          },
          {
            'title': 'Quiz Score',
            'value': '85%',
            'icon': Icons.quiz_outlined,
            'color': ModernTheme.accentTeal,
            'trend': '+5%'
          },
          {
            'title': 'Library',
            'value': '3',
            'icon': Icons.menu_book_outlined,
            'color': ModernTheme.primaryPurple,
            'trend': null
          },
        ];
      case 'parent':
        return [
          {
            'title': 'Children',
            'value': '2',
            'icon': Icons.child_care_outlined,
            'color': ModernTheme.primaryBlue,
            'trend': null
          },
          {
            'title': 'Avg Grade',
            'value': 'A-',
            'icon': Icons.grade_outlined,
            'color': ModernTheme.success,
            'trend': '+1'
          },
          {
            'title': 'Attendance',
            'value': '95%',
            'icon': Icons.fact_check_outlined,
            'color': ModernTheme.accentTeal,
            'trend': '+3%'
          },
          {
            'title': 'Messages',
            'value': '5',
            'icon': Icons.message_outlined,
            'color': ModernTheme.warning,
            'trend': null
          },
        ];
      case 'school_admin':
        return [
          {
            'title': 'Teachers',
            'value': '45',
            'icon': Icons.people_outlined,
            'color': ModernTheme.primaryBlue,
            'trend': '+3'
          },
          {
            'title': 'Students',
            'value': '1,247',
            'icon': Icons.school_outlined,
            'color': ModernTheme.accentTeal,
            'trend': '+56'
          },
          {
            'title': 'Classes',
            'value': '42',
            'icon': Icons.class_outlined,
            'color': ModernTheme.primaryPurple,
            'trend': null
          },
          {
            'title': 'Attendance',
            'value': '93%',
            'icon': Icons.fact_check_outlined,
            'color': ModernTheme.success,
            'trend': '+1%'
          },
        ];
      case 'district_officer':
        return [
          {
            'title': 'Schools',
            'value': '24',
            'icon': Icons.location_city_outlined,
            'color': ModernTheme.primaryBlue,
            'trend': '+2'
          },
          {
            'title': 'Teachers',
            'value': '842',
            'icon': Icons.people_outlined,
            'color': ModernTheme.accentTeal,
            'trend': '+35'
          },
          {
            'title': 'Students',
            'value': '15.2K',
            'icon': Icons.school_outlined,
            'color': ModernTheme.primaryPurple,
            'trend': '+1.2K'
          },
          {
            'title': 'Avg Score',
            'value': '72%',
            'icon': Icons.assessment_outlined,
            'color': ModernTheme.success,
            'trend': '+3%'
          },
        ];
      case 'super_admin':
        return [
          {
            'title': 'Districts',
            'value': '16',
            'icon': Icons.map_outlined,
            'color': ModernTheme.primaryBlue,
            'trend': null
          },
          {
            'title': 'Schools',
            'value': '384',
            'icon': Icons.location_city_outlined,
            'color': ModernTheme.accentTeal,
            'trend': '+12'
          },
          {
            'title': 'Users',
            'value': '28.5K',
            'icon': Icons.people_outlined,
            'color': ModernTheme.primaryPurple,
            'trend': '+2.1K'
          },
          {
            'title': 'System',
            'value': '99.9%',
            'icon': Icons.speed_outlined,
            'color': ModernTheme.success,
            'trend': null
          },
        ];
      default:
        return [
          {
            'title': 'Dashboard',
            'value': '-',
            'icon': Icons.dashboard_outlined,
            'color': ModernTheme.primaryBlue,
            'trend': null
          },
        ];
    }
  }

  /// Get teacher classes for attendance
  List<Map<String, dynamic>> getTeacherAttendanceClasses() {
    if (_teacherClasses.isNotEmpty) {
      return _teacherClasses;
    }
    // Demo classes
    return [
      {'id': 'class_5a', 'name': 'Class 5A'},
      {'id': 'class_5b', 'name': 'Class 5B'},
      {'id': 'class_6a', 'name': 'Class 6A'},
    ];
  }

  /// Get students for attendance marking
  List<Map<String, dynamic>> getClassStudentsForAttendance(String classId) {
    if (_classStudents.isNotEmpty && _loadedClassId == classId) {
      return _classStudents;
    }
    // Demo data
    return [
      {'id': 'student_1', 'name': 'Kofi Mensah', 'rollNo': 'S001'},
      {'id': 'student_2', 'name': 'Ama Serwaa', 'rollNo': 'S002'},
      {'id': 'student_3', 'name': 'Kwame Asante', 'rollNo': 'S003'},
      {'id': 'student_4', 'name': 'Akosua Boateng', 'rollNo': 'S004'},
      {'id': 'student_5', 'name': 'Yaw Opoku', 'rollNo': 'S005'},
    ];
  }

  /// Get parent children
  List<Map<String, dynamic>> getParentChildrenData() {
    if (_parentChildren.isNotEmpty) {
      return _parentChildren;
    }
    // Demo data
    return [
      {
        'id': 'child_1',
        'name': 'Kofi Junior',
        'class': 'Class 5A',
        'attendance': '95%'
      },
      {
        'id': 'child_2',
        'name': 'Ama Junior',
        'class': 'Class 3B',
        'attendance': '92%'
      },
    ];
  }

  /// Get teacher classes for QR
  List<Map<String, dynamic>> getTeacherClassesForQr() {
    if (_teacherClasses.isNotEmpty) {
      return _teacherClasses;
    }
    return [
      {'id': 'class_1', 'name': 'Grade 5A - Mathematics'},
      {'id': 'class_2', 'name': 'Grade 5B - Mathematics'},
      {'id': 'class_3', 'name': 'Grade 6A - Science'},
    ];
  }

  /// Get student classes for QR
  List<Map<String, dynamic>> getStudentClassesForQr() {
    return [
      {'id': 'class_1', 'name': 'Grade 5A - Mathematics'},
      {'id': 'class_2', 'name': 'Grade 5A - English'},
      {'id': 'class_3', 'name': 'Grade 5A - Science'},
    ];
  }
}
