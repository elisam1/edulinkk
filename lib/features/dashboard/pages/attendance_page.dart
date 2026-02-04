import 'package:flutter/material.dart';
import '../../../core/theme/modern_theme.dart';
import '../utils/dashboard_utils.dart';

/// Attendance page content
class AttendancePage extends StatefulWidget {
  final String role;
  final bool isMobile;
  final EdgeInsets padding;
  final List<Map<String, dynamic>> teacherClasses;
  final List<Map<String, dynamic>> parentChildren;
  final Function(String) onClassSelected;
  final Function(String, String) onStatusChanged;
  final VoidCallback onSubmit;
  final VoidCallback onMarkAllPresent;
  final VoidCallback onMarkAllAbsent;
  final String? selectedClassId;
  final Map<String, String> attendanceStatus;
  final List<Map<String, dynamic>> Function(String) getClassStudents;

  const AttendancePage({
    super.key,
    required this.role,
    required this.isMobile,
    required this.padding,
    required this.teacherClasses,
    required this.parentChildren,
    required this.onClassSelected,
    required this.onStatusChanged,
    required this.onSubmit,
    required this.onMarkAllPresent,
    required this.onMarkAllAbsent,
    this.selectedClassId,
    required this.attendanceStatus,
    required this.getClassStudents,
  });

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  @override
  Widget build(BuildContext context) {
    final isTeacher = widget.role == 'teacher';
    final isParent = widget.role == 'parent';

    return SingleChildScrollView(
      padding: widget.padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPageHeader(
            'Attendance',
            isTeacher
                ? 'Mark and track student attendance'
                : 'View attendance records',
          ),
          const SizedBox(height: 24),

          // Today's Attendance Summary
          _buildSectionCard(
            title: "Today's Summary",
            child: Row(
              children: [
                Expanded(
                    child:
                        _buildMiniStat('Present', '142', ModernTheme.success)),
                Expanded(
                    child: _buildMiniStat('Absent', '8', ModernTheme.error)),
                Expanded(
                    child: _buildMiniStat('Late', '5', ModernTheme.warning)),
                Expanded(
                    child: _buildMiniStat('Excused', '3', ModernTheme.info)),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // For teachers: Class selection and mark attendance
          if (isTeacher) ...[
            _buildSectionCard(
              title: 'Select Class',
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: widget.teacherClasses.map((classItem) {
                    final isSelected =
                        widget.selectedClassId == classItem['id'];
                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: ChoiceChip(
                        label: Text(classItem['name'] as String),
                        selected: isSelected,
                        onSelected: (selected) {
                          widget.onClassSelected(
                              selected ? classItem['id'] as String : '');
                        },
                        selectedColor: ModernTheme.primaryBlue.withAlpha(30),
                        backgroundColor: Colors.grey.shade100,
                        labelStyle: TextStyle(
                          color: isSelected
                              ? ModernTheme.primaryBlue
                              : Colors.grey.shade700,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (widget.selectedClassId != null &&
                widget.selectedClassId!.isNotEmpty) ...[
              // Date selector
              _buildSectionCard(
                title: 'Attendance Date',
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: ModernTheme.primaryBlue.withAlpha(20),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today,
                              color: ModernTheme.primaryBlue, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            DashboardUtils.formatDate(DateTime.now()),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: ModernTheme.primaryBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Today',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Quick actions
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: widget.onMarkAllPresent,
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: const Text('Mark All Present'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: ModernTheme.success,
                        side: const BorderSide(color: ModernTheme.success),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: widget.onMarkAllAbsent,
                      icon: const Icon(Icons.cancel_outlined, size: 18),
                      label: const Text('Mark All Absent'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: ModernTheme.error,
                        side: const BorderSide(color: ModernTheme.error),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Student list for marking attendance
              _buildSectionCard(
                title: 'Mark Attendance',
                child: Column(
                  children: widget
                      .getClassStudents(widget.selectedClassId!)
                      .map((student) => _buildStudentAttendanceRow(student))
                      .toList(),
                ),
              ),
              const SizedBox(height: 24),

              // Submit button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: widget.onSubmit,
                  icon: const Icon(Icons.save),
                  label: const Text('Submit Attendance'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(48),
                alignment: Alignment.center,
                child: Column(
                  children: [
                    Icon(
                      Icons.class_outlined,
                      size: 80,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Select a class to mark attendance',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],

          // For parents: Child attendance history
          if (isParent) ...[
            _buildSectionCard(
              title: "My Children's Attendance",
              child: Column(
                children: widget.parentChildren.map((child) {
                  return _buildChildAttendanceCard(child);
                }).toList(),
              ),
            ),
          ],

          // Attendance history (for everyone)
          const SizedBox(height: 24),
          _buildSectionCard(
            title: 'Recent Attendance Records',
            child: Column(
              children: [
                _buildAttendanceHistoryItem(
                    'Monday, Jan 27', 'Class 5A', 30, 2, 1),
                _buildAttendanceHistoryItem(
                    'Friday, Jan 24', 'Class 5A', 31, 1, 0),
                _buildAttendanceHistoryItem(
                    'Thursday, Jan 23', 'Class 5A', 29, 3, 1),
                _buildAttendanceHistoryItem(
                    'Wednesday, Jan 22', 'Class 5A', 32, 0, 0),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionCard({
    required String title,
    required Widget child,
    Widget? trailing,
  }) {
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
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1F2937),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }

  Widget _buildMiniStat(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color.withAlpha(200),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentAttendanceRow(Map<String, dynamic> student) {
    final studentId = student['id'] as String;
    final status = widget.attendanceStatus[studentId] ?? 'present';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _getAttendanceStatusColor(status).withAlpha(10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getAttendanceStatusColor(status).withAlpha(50),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor:
                DashboardUtils.getColorFromName(student['name'] as String),
            child: Text(
              DashboardUtils.getInitials(student['name'] as String),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student['name'] as String,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                Text(
                  'Roll No: ${student['rollNo']}',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildAttendanceStatusChip(
                  'P', 'present', studentId, ModernTheme.success),
              const SizedBox(width: 8),
              _buildAttendanceStatusChip(
                  'A', 'absent', studentId, ModernTheme.error),
              const SizedBox(width: 8),
              _buildAttendanceStatusChip(
                  'L', 'late', studentId, ModernTheme.warning),
              const SizedBox(width: 8),
              _buildAttendanceStatusChip(
                  'E', 'excused', studentId, ModernTheme.info),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceStatusChip(
      String label, String statusValue, String studentId, Color color) {
    final isSelected = widget.attendanceStatus[studentId] == statusValue;

    return InkWell(
      onTap: () => widget.onStatusChanged(studentId, statusValue),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey.shade600,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  Color _getAttendanceStatusColor(String status) {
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

  Widget _buildChildAttendanceCard(Map<String, dynamic> child) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor:
                    DashboardUtils.getColorFromName(child['name'] as String),
                child: Text(
                  DashboardUtils.getInitials(child['name'] as String),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      child['name'] as String,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      child['class'] as String? ?? 'Class Unknown',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: ModernTheme.success.withAlpha(25),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  child['attendance'] as String? ?? '95%',
                  style: const TextStyle(
                    color: ModernTheme.success,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildMiniStat('Present', '72', ModernTheme.success),
              const SizedBox(width: 8),
              _buildMiniStat('Absent', '2', ModernTheme.error),
              const SizedBox(width: 8),
              _buildMiniStat('Late', '1', ModernTheme.warning),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceHistoryItem(
      String date, String className, int present, int absent, int late) {
    final total = present + absent + late;
    final percentage =
        total > 0 ? (present / total * 100).toStringAsFixed(0) : '0';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  className,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildAttendanceBadge('$present', ModernTheme.success),
              const SizedBox(width: 4),
              _buildAttendanceBadge('$absent', ModernTheme.error),
              const SizedBox(width: 4),
              _buildAttendanceBadge('$late', ModernTheme.warning),
            ],
          ),
          const SizedBox(width: 12),
          Text(
            '$percentage%',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: int.parse(percentage) >= 90
                  ? ModernTheme.success
                  : int.parse(percentage) >= 70
                      ? ModernTheme.warning
                      : ModernTheme.error,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceBadge(String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        value,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
