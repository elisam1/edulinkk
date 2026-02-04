import 'package:flutter/material.dart';
import '../../../core/theme/modern_theme.dart';

/// Schedule card widget
class ScheduleCard extends StatelessWidget {
  final String role;

  const ScheduleCard({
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
                "Today's Schedule",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1F2937),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: ModernTheme.primaryBlue.withAlpha(20),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _formatDate(DateTime.now()),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: ModernTheme.primaryBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ..._getScheduleItems().map((item) => _buildScheduleItem(
                time: item['time'] as String,
                event: item['event'] as String,
                color: item['color'] as Color,
              )),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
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
    return '${months[date.month - 1]} ${date.day}';
  }

  List<Map<String, dynamic>> _getScheduleItems() {
    switch (role) {
      case 'teacher':
        return [
          {
            'time': '08:00 AM',
            'event': 'Class 5A - Math',
            'color': ModernTheme.primaryBlue
          },
          {
            'time': '10:00 AM',
            'event': 'Class 5B - Math',
            'color': ModernTheme.accentTeal
          },
          {'time': '12:00 PM', 'event': 'Lunch Break', 'color': Colors.orange},
          {
            'time': '01:00 PM',
            'event': 'Class 6A - Science',
            'color': ModernTheme.primaryPurple
          },
          {
            'time': '03:00 PM',
            'event': 'Staff Meeting',
            'color': ModernTheme.success
          },
        ];
      case 'student':
        return [
          {
            'time': '08:00 AM',
            'event': 'Mathematics',
            'color': ModernTheme.primaryBlue
          },
          {
            'time': '09:30 AM',
            'event': 'English',
            'color': ModernTheme.accentTeal
          },
          {
            'time': '11:00 AM',
            'event': 'Science',
            'color': ModernTheme.primaryPurple
          },
          {'time': '12:30 PM', 'event': 'Lunch Break', 'color': Colors.orange},
          {
            'time': '01:30 PM',
            'event': 'Social Studies',
            'color': ModernTheme.success
          },
          {
            'time': '03:00 PM',
            'event': 'Physical Education',
            'color': ModernTheme.warning
          },
        ];
      case 'parent':
        return [
          {
            'time': '10:00 AM',
            'event': 'Parent-Teacher Meeting',
            'color': ModernTheme.primaryBlue
          },
          {
            'time': '02:00 PM',
            'event': 'Pick up Kofi',
            'color': ModernTheme.success
          },
          {
            'time': '04:00 PM',
            'event': 'Homework Help',
            'color': ModernTheme.accentTeal
          },
        ];
      case 'school_admin':
        return [
          {
            'time': '08:00 AM',
            'event': 'Morning Assembly',
            'color': ModernTheme.primaryBlue
          },
          {
            'time': '10:00 AM',
            'event': 'Budget Review',
            'color': ModernTheme.warning
          },
          {'time': '12:00 PM', 'event': 'Lunch', 'color': Colors.orange},
          {
            'time': '02:00 PM',
            'event': 'Teacher Evaluation',
            'color': ModernTheme.primaryPurple
          },
          {
            'time': '04:00 PM',
            'event': 'Parent Meeting',
            'color': ModernTheme.accentTeal
          },
        ];
      case 'district_officer':
        return [
          {
            'time': '09:00 AM',
            'event': 'School Inspection',
            'color': ModernTheme.primaryBlue
          },
          {
            'time': '12:00 PM',
            'event': 'Report Review',
            'color': ModernTheme.accentTeal
          },
          {
            'time': '02:00 PM',
            'event': 'District Meeting',
            'color': ModernTheme.primaryPurple
          },
          {
            'time': '04:00 PM',
            'event': 'Policy Update',
            'color': ModernTheme.warning
          },
        ];
      case 'super_admin':
        return [
          {
            'time': '09:00 AM',
            'event': 'System Review',
            'color': ModernTheme.primaryBlue
          },
          {
            'time': '11:00 AM',
            'event': 'District Heads Meeting',
            'color': ModernTheme.accentTeal
          },
          {
            'time': '02:00 PM',
            'event': 'Analytics Review',
            'color': ModernTheme.primaryPurple
          },
          {
            'time': '04:00 PM',
            'event': 'Planning Session',
            'color': ModernTheme.success
          },
        ];
      default:
        return [
          {
            'time': '09:00 AM',
            'event': 'Start of Day',
            'color': ModernTheme.primaryBlue
          },
        ];
    }
  }

  Widget _buildScheduleItem(
      {required String time, required String event, required Color color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 40,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                time,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                ),
              ),
              Text(
                event,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
