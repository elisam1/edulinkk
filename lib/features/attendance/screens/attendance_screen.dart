import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../data/models/student_model.dart';
import '../../../core/constants/app_constants.dart';
import 'qr_attendance_screen.dart';

/// Attendance marking screen for teachers
///
/// Allows teachers to mark attendance for their classes
class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  DateTime _selectedDate = DateTime.now();
  String? _selectedClassId;
  final Map<String, String> _attendanceRecords = {};

  // Demo data - In real app, this comes from a BLoC/repository
  final List<Map<String, String>> _classes = [
    {'id': '1', 'name': 'Grade 5A'},
    {'id': '2', 'name': 'Grade 5B'},
    {'id': '3', 'name': 'Grade 6A'},
  ];

  final List<StudentModel> _demoStudents = [
    StudentModel(
      id: '1',
      studentNumber: 'STU001',
      fullName: 'Kwame Mensah',
      dateOfBirth: DateTime(2012, 5, 15),
      gender: AppConstants.genderMale,
      classId: '1',
      schoolId: 'school1',
      createdAt: DateTime.now(),
    ),
    StudentModel(
      id: '2',
      studentNumber: 'STU002',
      fullName: 'Ama Asante',
      dateOfBirth: DateTime(2012, 8, 20),
      gender: AppConstants.genderFemale,
      classId: '1',
      schoolId: 'school1',
      createdAt: DateTime.now(),
    ),
    StudentModel(
      id: '3',
      studentNumber: 'STU003',
      fullName: 'Kofi Boateng',
      dateOfBirth: DateTime(2012, 3, 10),
      gender: AppConstants.genderMale,
      classId: '1',
      schoolId: 'school1',
      createdAt: DateTime.now(),
    ),
  ];

  @override
  void initState() {
    super.initState();
    // Initialize all students as present by default
    for (var student in _demoStudents) {
      _attendanceRecords[student.id] = AppConstants.attendancePresent;
    }
  }

  void _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now(),
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _submitAttendance() {
    // In real app, this would call a BLoC event to save attendance
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Attendance recorded successfully'),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.pop(context);
  }

  String _getAttendanceStatus(String studentId) {
    return _attendanceRecords[studentId] ?? AppConstants.attendancePresent;
  }

  void _updateAttendance(String studentId, String status) {
    setState(() {
      _attendanceRecords[studentId] = status;
    });
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case AppConstants.attendancePresent:
        return Colors.green;
      case AppConstants.attendanceAbsent:
        return Colors.red;
      case AppConstants.attendanceLate:
        return Colors.orange;
      case AppConstants.attendanceExcused:
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case AppConstants.attendancePresent:
        return Icons.check_circle;
      case AppConstants.attendanceAbsent:
        return Icons.cancel;
      case AppConstants.attendanceLate:
        return Icons.access_time;
      case AppConstants.attendanceExcused:
        return Icons.info;
      default:
        return Icons.help;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mark Attendance'),
        actions: [
          // QR Code Attendance Button
          IconButton(
            onPressed: () {
              if (_selectedClassId == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please select a class first'),
                    backgroundColor: Colors.orange,
                  ),
                );
                return;
              }
              final selectedClass = _classes.firstWhere(
                (c) => c['id'] == _selectedClassId,
              );
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => QrAttendanceScreen(
                    isTeacher: true,
                    classId: _selectedClassId!,
                    className: selectedClass['name']!,
                    teacherId: 'teacher_1', // In real app, from auth
                  ),
                ),
              );
            },
            icon: const Icon(Icons.qr_code),
            tooltip: 'QR Attendance',
          ),
          TextButton.icon(
            onPressed: _submitAttendance,
            icon: const Icon(Icons.save, color: Colors.white),
            label: const Text(
              'Save',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Date and Class Selection Header
          Container(
            color: Colors.grey[100],
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Date Selector
                InkWell(
                  onTap: _selectDate,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 20),
                        const SizedBox(width: 12),
                        Text(
                          DateFormat('EEEE, MMMM dd, yyyy')
                              .format(_selectedDate),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const Spacer(),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Class Selector
                DropdownButtonFormField<String>(
                  // ignore: deprecated_member_use
                  value: _selectedClassId,
                  decoration: const InputDecoration(
                    labelText: 'Select Class',
                    prefixIcon: Icon(Icons.class_),
                  ),
                  items: _classes.map((classItem) {
                    return DropdownMenuItem<String>(
                      value: classItem['id'],
                      child: Text(classItem['name']!),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedClassId = value;
                    });
                  },
                ),
              ],
            ),
          ),

          // Attendance Summary
          Container(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _SummaryChip(
                  label: 'Present',
                  count: _attendanceRecords.values
                      .where((s) => s == AppConstants.attendancePresent)
                      .length,
                  color: Colors.green,
                ),
                _SummaryChip(
                  label: 'Absent',
                  count: _attendanceRecords.values
                      .where((s) => s == AppConstants.attendanceAbsent)
                      .length,
                  color: Colors.red,
                ),
                _SummaryChip(
                  label: 'Late',
                  count: _attendanceRecords.values
                      .where((s) => s == AppConstants.attendanceLate)
                      .length,
                  color: Colors.orange,
                ),
                _SummaryChip(
                  label: 'Excused',
                  count: _attendanceRecords.values
                      .where((s) => s == AppConstants.attendanceExcused)
                      .length,
                  color: Colors.blue,
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Student List
          Expanded(
            child: _selectedClassId == null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.class_,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Select a class to mark attendance',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _demoStudents.length,
                    itemBuilder: (context, index) {
                      final student = _demoStudents[index];
                      final status = _getAttendanceStatus(student.id);

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: _getStatusColor(status),
                            child: Icon(
                              _getStatusIcon(status),
                              color: Colors.white,
                            ),
                          ),
                          title: Text(student.fullName),
                          subtitle: Text(
                              '${student.studentNumber} • Age: ${student.age}'),
                          trailing: PopupMenuButton<String>(
                            icon: const Icon(Icons.more_vert),
                            onSelected: (value) {
                              _updateAttendance(student.id, value);
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: AppConstants.attendancePresent,
                                child: Row(
                                  children: [
                                    Icon(Icons.check_circle,
                                        color: Colors.green),
                                    const SizedBox(width: 8),
                                    const Text('Present'),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: AppConstants.attendanceAbsent,
                                child: Row(
                                  children: [
                                    Icon(Icons.cancel, color: Colors.red),
                                    const SizedBox(width: 8),
                                    const Text('Absent'),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: AppConstants.attendanceLate,
                                child: Row(
                                  children: [
                                    Icon(Icons.access_time,
                                        color: Colors.orange),
                                    const SizedBox(width: 8),
                                    const Text('Late'),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: AppConstants.attendanceExcused,
                                child: Row(
                                  children: [
                                    Icon(Icons.info, color: Colors.blue),
                                    const SizedBox(width: 8),
                                    const Text('Excused'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// Summary chip widget
class _SummaryChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _SummaryChip({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withAlpha(25),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color),
          ),
          child: Text(
            count.toString(),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}
