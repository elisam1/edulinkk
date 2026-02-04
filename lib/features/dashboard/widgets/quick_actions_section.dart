import 'package:flutter/material.dart';
import '../../../core/theme/modern_theme.dart';

/// Quick actions section widget
class QuickActionsSection extends StatelessWidget {
  final String role;
  final bool isMobile;
  final Function(String) onActionTap;

  const QuickActionsSection({
    super.key,
    required this.role,
    required this.isMobile,
    required this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _getQuickActions().map((action) {
              return _buildQuickActionChip(
                label: action['label'] as String,
                icon: action['icon'] as IconData,
                color: action['color'] as Color,
                onTap: () => onActionTap(action['action'] as String),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getQuickActions() {
    switch (role) {
      case 'teacher':
        return [
          {
            'label': 'Mark Attendance',
            'icon': Icons.fact_check_outlined,
            'color': ModernTheme.success,
            'action': 'attendance',
          },
          {
            'label': 'Create Quiz',
            'icon': Icons.quiz_outlined,
            'color': ModernTheme.primaryPurple,
            'action': 'create_quiz',
          },
          {
            'label': 'Send Message',
            'icon': Icons.message_outlined,
            'color': ModernTheme.primaryBlue,
            'action': 'messages',
          },
          {
            'label': 'View Reports',
            'icon': Icons.assessment_outlined,
            'color': ModernTheme.accentTeal,
            'action': 'reports',
          },
          {
            'label': 'QR Attendance',
            'icon': Icons.qr_code_rounded,
            'color': ModernTheme.success,
            'action': 'qr_attendance',
          },
        ];
      case 'student':
        return [
          {
            'label': 'Take Quiz',
            'icon': Icons.quiz_outlined,
            'color': ModernTheme.primaryPurple,
            'action': 'quizzes',
          },
          {
            'label': 'Browse Library',
            'icon': Icons.menu_book_outlined,
            'color': ModernTheme.accentTeal,
            'action': 'library',
          },
          {
            'label': 'View Schedule',
            'icon': Icons.calendar_today_outlined,
            'color': ModernTheme.primaryBlue,
            'action': 'schedule',
          },
          {
            'label': 'Achievements',
            'icon': Icons.emoji_events_outlined,
            'color': ModernTheme.warning,
            'action': 'achievements',
          },
          {
            'label': 'Scan QR',
            'icon': Icons.qr_code_scanner_rounded,
            'color': ModernTheme.success,
            'action': 'scan_qr',
          },
        ];
      case 'parent':
        return [
          {
            'label': 'View Attendance',
            'icon': Icons.fact_check_outlined,
            'color': ModernTheme.success,
            'action': 'attendance',
          },
          {
            'label': 'Report Card',
            'icon': Icons.assessment_outlined,
            'color': ModernTheme.primaryPurple,
            'action': 'report_card',
          },
          {
            'label': 'Message Teacher',
            'icon': Icons.message_outlined,
            'color': ModernTheme.primaryBlue,
            'action': 'messages',
          },
          {
            'label': 'School Events',
            'icon': Icons.event_outlined,
            'color': ModernTheme.accentTeal,
            'action': 'events',
          },
        ];
      case 'school_admin':
        return [
          {
            'label': 'Add Teacher',
            'icon': Icons.person_add_outlined,
            'color': ModernTheme.primaryBlue,
            'action': 'add_teacher',
          },
          {
            'label': 'Add Student',
            'icon': Icons.school_outlined,
            'color': ModernTheme.accentTeal,
            'action': 'add_student',
          },
          {
            'label': 'View Analytics',
            'icon': Icons.analytics_outlined,
            'color': ModernTheme.primaryPurple,
            'action': 'analytics',
          },
          {
            'label': 'School Report',
            'icon': Icons.assessment_outlined,
            'color': ModernTheme.success,
            'action': 'report',
          },
        ];
      case 'district_officer':
        return [
          {
            'label': 'Schools Overview',
            'icon': Icons.location_city_outlined,
            'color': ModernTheme.primaryBlue,
            'action': 'schools',
          },
          {
            'label': 'District Reports',
            'icon': Icons.analytics_outlined,
            'color': ModernTheme.primaryPurple,
            'action': 'reports',
          },
          {
            'label': 'Competitions',
            'icon': Icons.emoji_events_outlined,
            'color': ModernTheme.warning,
            'action': 'competitions',
          },
          {
            'label': 'Announcements',
            'icon': Icons.campaign_outlined,
            'color': ModernTheme.accentTeal,
            'action': 'announcements',
          },
        ];
      case 'super_admin':
        return [
          {
            'label': 'Manage Districts',
            'icon': Icons.map_outlined,
            'color': ModernTheme.primaryBlue,
            'action': 'districts',
          },
          {
            'label': 'Manage Schools',
            'icon': Icons.location_city_outlined,
            'color': ModernTheme.accentTeal,
            'action': 'schools',
          },
          {
            'label': 'User Management',
            'icon': Icons.people_outlined,
            'color': ModernTheme.primaryPurple,
            'action': 'users',
          },
          {
            'label': 'System Settings',
            'icon': Icons.settings_outlined,
            'color': ModernTheme.warning,
            'action': 'settings',
          },
        ];
      default:
        return [
          {
            'label': 'Dashboard',
            'icon': Icons.dashboard_outlined,
            'color': ModernTheme.primaryBlue,
            'action': 'dashboard',
          },
        ];
    }
  }

  Widget _buildQuickActionChip({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(5),
                blurRadius: 10,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withAlpha(25),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Color(0xFF374151),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
