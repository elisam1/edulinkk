import 'package:flutter/material.dart';
import '../../../core/theme/modern_theme.dart';

/// Recent activity section widget
class RecentActivitySection extends StatelessWidget {
  final String role;

  const RecentActivitySection({
    super.key,
    required this.role,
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Activity',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1F2937),
                ),
              ),
              TextButton(
                onPressed: () {},
                child: Text(
                  'View All',
                  style: TextStyle(
                    color: ModernTheme.primaryBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ..._getActivities().map((activity) => _buildActivityItem(
                title: activity['title'] as String,
                subtitle: activity['subtitle'] as String,
                time: activity['time'] as String,
                icon: activity['icon'] as IconData,
                color: activity['color'] as Color,
              )),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getActivities() {
    switch (role) {
      case 'teacher':
        return [
          {
            'title': 'Quiz Completed',
            'subtitle': 'Class 5A finished Math Quiz',
            'time': '2 mins ago',
            'icon': Icons.quiz_outlined,
            'color': ModernTheme.primaryPurple,
          },
          {
            'title': 'Attendance Marked',
            'subtitle': 'Class 5B - 32 present',
            'time': '1 hour ago',
            'icon': Icons.fact_check_outlined,
            'color': ModernTheme.success,
          },
          {
            'title': 'New Message',
            'subtitle': 'From: Kofi Mensah\'s parent',
            'time': '2 hours ago',
            'icon': Icons.message_outlined,
            'color': ModernTheme.primaryBlue,
          },
          {
            'title': 'Library Request',
            'subtitle': 'New book request pending',
            'time': '3 hours ago',
            'icon': Icons.menu_book_outlined,
            'color': ModernTheme.accentTeal,
          },
        ];
      case 'student':
        return [
          {
            'title': 'Quiz Score',
            'subtitle': 'You scored 85% in Math Quiz',
            'time': '30 mins ago',
            'icon': Icons.emoji_events_outlined,
            'color': ModernTheme.warning,
          },
          {
            'title': 'Attendance',
            'subtitle': 'Marked present for today',
            'time': '2 hours ago',
            'icon': Icons.fact_check_outlined,
            'color': ModernTheme.success,
          },
          {
            'title': 'Library Book',
            'subtitle': 'Return due in 3 days',
            'time': '1 day ago',
            'icon': Icons.menu_book_outlined,
            'color': ModernTheme.primaryPurple,
          },
          {
            'title': 'New Assignment',
            'subtitle': 'Science homework posted',
            'time': '2 days ago',
            'icon': Icons.assignment_outlined,
            'color': ModernTheme.primaryBlue,
          },
        ];
      case 'parent':
        return [
          {
            'title': 'Report Card',
            'subtitle': 'Term 1 report available',
            'time': '1 hour ago',
            'icon': Icons.assessment_outlined,
            'color': ModernTheme.primaryPurple,
          },
          {
            'title': 'Attendance Update',
            'subtitle': 'Kofi present today',
            'time': '3 hours ago',
            'icon': Icons.fact_check_outlined,
            'color': ModernTheme.success,
          },
          {
            'title': 'Teacher Message',
            'subtitle': 'From: Mr. Asante (Math)',
            'time': '1 day ago',
            'icon': Icons.message_outlined,
            'color': ModernTheme.primaryBlue,
          },
          {
            'title': 'Fee Reminder',
            'subtitle': 'Term 2 fees due next week',
            'time': '2 days ago',
            'icon': Icons.payment_outlined,
            'color': ModernTheme.warning,
          },
        ];
      case 'school_admin':
        return [
          {
            'title': 'New Teacher',
            'subtitle': 'Ama Serwaa joined',
            'time': '1 hour ago',
            'icon': Icons.person_add_outlined,
            'color': ModernTheme.primaryBlue,
          },
          {
            'title': 'Attendance Report',
            'subtitle': '94% overall attendance today',
            'time': '3 hours ago',
            'icon': Icons.fact_check_outlined,
            'color': ModernTheme.success,
          },
          {
            'title': 'New Enrollments',
            'subtitle': '12 students enrolled this week',
            'time': '1 day ago',
            'icon': Icons.school_outlined,
            'color': ModernTheme.accentTeal,
          },
          {
            'title': 'District Notice',
            'subtitle': 'Important announcement received',
            'time': '2 days ago',
            'icon': Icons.campaign_outlined,
            'color': ModernTheme.warning,
          },
        ];
      case 'district_officer':
        return [
          {
            'title': 'School Report',
            'subtitle': 'Monthly reports submitted',
            'time': '2 hours ago',
            'icon': Icons.assessment_outlined,
            'color': ModernTheme.primaryPurple,
          },
          {
            'title': 'Competition Results',
            'subtitle': 'Science Quiz finals complete',
            'time': '1 day ago',
            'icon': Icons.emoji_events_outlined,
            'color': ModernTheme.warning,
          },
          {
            'title': 'New School',
            'subtitle': 'Unity Basic School registered',
            'time': '3 days ago',
            'icon': Icons.location_city_outlined,
            'color': ModernTheme.primaryBlue,
          },
          {
            'title': 'Analytics Update',
            'subtitle': 'Weekly performance data ready',
            'time': '4 days ago',
            'icon': Icons.analytics_outlined,
            'color': ModernTheme.accentTeal,
          },
        ];
      case 'super_admin':
        return [
          {
            'title': 'System Update',
            'subtitle': 'New features deployed',
            'time': '1 hour ago',
            'icon': Icons.system_update_outlined,
            'color': ModernTheme.success,
          },
          {
            'title': 'New District',
            'subtitle': 'Ashanti Region added',
            'time': '1 day ago',
            'icon': Icons.map_outlined,
            'color': ModernTheme.primaryBlue,
          },
          {
            'title': 'User Growth',
            'subtitle': '+500 users this month',
            'time': '3 days ago',
            'icon': Icons.people_outlined,
            'color': ModernTheme.accentTeal,
          },
          {
            'title': 'Performance',
            'subtitle': 'System running at 99.9%',
            'time': '5 days ago',
            'icon': Icons.speed_outlined,
            'color': ModernTheme.warning,
          },
        ];
      default:
        return [
          {
            'title': 'Welcome',
            'subtitle': 'Welcome to EduLink',
            'time': 'Just now',
            'icon': Icons.celebration_outlined,
            'color': ModernTheme.primaryBlue,
          },
        ];
    }
  }

  Widget _buildActivityItem({
    required String title,
    required String subtitle,
    required String time,
    required IconData icon,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
}
