import 'package:flutter/material.dart';
import '../../../core/theme/modern_theme.dart';

/// Utility functions for the dashboard
class DashboardUtils {
  /// Get greeting based on time of day
  static String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  /// Format date
  static String formatDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    final days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    return '${days[date.weekday % 7]}, ${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  /// Get initials from name
  static String getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return parts.first.isNotEmpty ? parts.first[0].toUpperCase() : '?';
  }

  /// Get user initials from name
  static String getUserInitials(String? userName) {
    if (userName == null || userName.isEmpty) return 'U';
    return getInitials(userName);
  }

  /// Get role initials
  static String getRoleInitials(String role) {
    switch (role) {
      case 'teacher':
        return 'T';
      case 'student':
        return 'S';
      case 'parent':
        return 'P';
      case 'school_admin':
        return 'SA';
      case 'district_officer':
        return 'DO';
      case 'super_admin':
        return 'SU';
      default:
        return 'U';
    }
  }

  /// Get role display name
  static String getRoleDisplayName(String role) {
    switch (role) {
      case 'teacher':
        return 'Teacher';
      case 'student':
        return 'Student';
      case 'parent':
        return 'Parent/Guardian';
      case 'school_admin':
        return 'School Administrator';
      case 'district_officer':
        return 'District Officer';
      case 'super_admin':
        return 'Super Admin';
      default:
        return 'User';
    }
  }

  /// Get color from name (for avatar background)
  static Color getColorFromName(String name) {
    final colors = [
      ModernTheme.primaryBlue,
      ModernTheme.accentTeal,
      ModernTheme.primaryPurple,
      ModernTheme.success,
      ModernTheme.warning,
      const Color(0xFFE91E63),
      const Color(0xFF9C27B0),
      const Color(0xFF3F51B5),
      const Color(0xFF00BCD4),
      const Color(0xFF009688),
    ];
    final hash = name.hashCode.abs();
    return colors[hash % colors.length];
  }

  /// Get attendance status color
  static Color getAttendanceStatusColor(String status) {
    switch (status) {
      case 'present':
        return ModernTheme.success;
      case 'absent':
        return ModernTheme.error;
      case 'late':
        return ModernTheme.warning;
      case 'excused':
        return ModernTheme.info;
      default:
        return Colors.grey;
    }
  }

  /// Get page title for index
  static String getPageTitle(List<Map<String, dynamic>> navItems, int index) {
    if (index < navItems.length) {
      return navItems[index]['label'] as String;
    }
    return 'Dashboard';
  }
}

/// Responsive utilities
class Responsive {
  /// Check if device is mobile
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 768;
  }

  /// Check if device is tablet
  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= 768 && width < 1024;
  }

  /// Check if device is desktop
  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= 1024;
  }

  /// Get responsive padding
  static EdgeInsets responsivePadding(BuildContext context) {
    if (isDesktop(context)) {
      return const EdgeInsets.all(32);
    } else if (isTablet(context)) {
      return const EdgeInsets.all(24);
    } else {
      return const EdgeInsets.all(16);
    }
  }

  /// Get responsive grid count
  static int responsiveGridCount(BuildContext context) {
    if (isDesktop(context)) return 4;
    if (isTablet(context)) return 3;
    return 2;
  }
}
