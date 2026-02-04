import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../data/models/report_model.dart';
import '../../../services/pdf_report_service.dart';
import '../bloc/report_bloc.dart';
import '../bloc/report_event.dart';
import '../bloc/report_state.dart';

class ReportsScreen extends StatefulWidget {
  final String userId;
  final String userRole;

  const ReportsScreen({
    super.key,
    required this.userId,
    required this.userRole,
  });

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  void _loadReports() {
    if (widget.userRole == 'student') {
      context.read<ReportBloc>().add(LoadStudentReports(widget.userId));
    }
    // Teachers and parents will select which reports to view
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Cards'),
        actions: [
          if (widget.userRole == 'teacher' || widget.userRole == 'admin')
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => _showGenerateReportSheet(context),
              tooltip: 'Generate Reports',
            ),
        ],
      ),
      body: BlocConsumer<ReportBloc, ReportState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: Colors.red,
              ),
            );
            context.read<ReportBloc>().add(const ClearReportError());
          }
          if (state.status == ReportStatus.exported &&
              state.exportedContent != null) {
            _showExportedContent(context, state.exportedContent!);
          }
        },
        builder: (context, state) {
          if (state.status == ReportStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.selectedReport != null) {
            return _ReportDetailView(
              report: state.selectedReport!,
              userRole: widget.userRole,
              onBack: () {
                context.read<ReportBloc>().add(const SelectReport(null));
              },
            );
          }

          if (!state.hasReports) {
            return _buildEmptyState();
          }

          return _buildReportsList(state);
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.assessment_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No Report Cards Yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.userRole == 'student'
                ? 'Your report cards will appear here\nonce published by your school'
                : 'Generate report cards for students\nto view them here',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[500]),
          ),
          if (widget.userRole == 'teacher' || widget.userRole == 'admin') ...[
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _showGenerateReportSheet(context),
              icon: const Icon(Icons.add),
              label: const Text('Generate Reports'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildReportsList(ReportState state) {
    final reportsByYear = state.reportsByYear;
    final years = reportsByYear.keys.toList()..sort((a, b) => b.compareTo(a));

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: years.length,
      itemBuilder: (context, index) {
        final year = years[index];
        final reports = reportsByYear[year]!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Academic Year $year',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ...reports.map((report) => _ReportCard(
                  report: report,
                  onTap: () {
                    context.read<ReportBloc>().add(SelectReport(report));
                  },
                )),
            if (index < years.length - 1) const Divider(height: 32),
          ],
        );
      },
    );
  }

  void _showGenerateReportSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _GenerateReportSheet(
        onGenerate: (classId, academicYear, term) {
          context.read<ReportBloc>().add(LoadClassReports(
                classId: classId,
                academicYear: academicYear,
                term: term,
              ));
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showExportedContent(BuildContext context, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report Exported'),
        content: const Text(
          'The report has been generated. You can copy it or share it.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: content));
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Copied to clipboard')),
              );
            },
            child: const Text('Copy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final ReportCardModel report;
  final VoidCallback onTap;

  const _ReportCard({
    required this.report,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final gradeColor = PdfReportService.getGradeColor(report.overallGrade);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: gradeColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    report.overallGrade,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: gradeColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report.termName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      report.reportTypeName,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.trending_up,
                          size: 16,
                          color: Colors.grey[500],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${report.overallAverage.toStringAsFixed(1)}% Average',
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Icon(
                          Icons.leaderboard,
                          size: 16,
                          color: Colors.grey[500],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Position: ${report.classPosition}',
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportDetailView extends StatelessWidget {
  final ReportCardModel report;
  final String userRole;
  final VoidCallback onBack;

  const _ReportDetailView({
    required this.report,
    required this.userRole,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(16),
          color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: onBack,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report.studentName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${report.className} • ${report.termName} ${report.academicYear}',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'export_html':
                      context.read<ReportBloc>().add(ExportReport(
                            report: report,
                            format: 'html',
                          ));
                      break;
                    case 'export_text':
                      context.read<ReportBloc>().add(ExportReport(
                            report: report,
                            format: 'text',
                          ));
                      break;
                    case 'share':
                      context.read<ReportBloc>().add(ShareReport(report));
                      break;
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'export_html',
                    child: Row(
                      children: [
                        Icon(Icons.code),
                        SizedBox(width: 8),
                        Text('Export as HTML'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'export_text',
                    child: Row(
                      children: [
                        Icon(Icons.text_snippet),
                        SizedBox(width: 8),
                        Text('Export as Text'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'share',
                    child: Row(
                      children: [
                        Icon(Icons.share),
                        SizedBox(width: 8),
                        Text('Share Summary'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Content
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Summary Cards
                _buildSummarySection(),
                const SizedBox(height: 24),

                // Subject Grades
                _buildGradesSection(context),
                const SizedBox(height: 24),

                // Attendance
                _buildAttendanceSection(),
                const SizedBox(height: 24),

                // Conduct
                _buildConductSection(),
                const SizedBox(height: 24),

                // Remarks
                _buildRemarksSection(context),

                const SizedBox(height: 32),

                // Grading Key
                _buildGradingKey(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummarySection() {
    final gradeColor = PdfReportService.getGradeColor(report.overallGrade);

    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            title: 'Overall Grade',
            value: report.overallGrade,
            subtitle:
                PdfReportService.getPerformanceLevel(report.overallAverage),
            color: gradeColor,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryCard(
            title: 'Average',
            value: '${report.overallAverage.toStringAsFixed(1)}%',
            subtitle: '${report.subjectGrades.length} subjects',
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryCard(
            title: 'Position',
            value: report.classPosition,
            subtitle: 'out of ${report.totalStudents}',
            color: Colors.purple,
          ),
        ),
      ],
    );
  }

  Widget _buildGradesSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Subject Performance',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(11)),
                ),
                child: const Row(
                  children: [
                    Expanded(
                        flex: 3,
                        child: Text('Subject',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold))),
                    Expanded(
                        child: Text('Class',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center)),
                    Expanded(
                        child: Text('Exam',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center)),
                    Expanded(
                        child: Text('Total',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center)),
                    Expanded(
                        child: Text('Grade',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center)),
                  ],
                ),
              ),
              // Rows
              ...report.subjectGrades.asMap().entries.map((entry) {
                final index = entry.key;
                final grade = entry.value;
                final isLast = index == report.subjectGrades.length - 1;
                final gradeColor = PdfReportService.getGradeColor(grade.grade);

                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: index % 2 == 0 ? Colors.grey[50] : Colors.white,
                    borderRadius: isLast
                        ? const BorderRadius.vertical(
                            bottom: Radius.circular(11))
                        : null,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              grade.subjectName,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w500),
                            ),
                            if (grade.subjectPosition != null)
                              Text(
                                'Position: ${grade.subjectPosition}',
                                style: TextStyle(
                                    fontSize: 11, color: Colors.grey[600]),
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Text(
                          grade.classScore.toStringAsFixed(0),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          grade.examScore.toStringAsFixed(0),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          grade.totalScore.toStringAsFixed(0),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: gradeColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            grade.grade,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: gradeColor,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAttendanceSection() {
    final attendance = report.attendance;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Attendance Record',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _AttendanceStat(
                    label: 'Total Days',
                    value: '${attendance.totalDays}',
                    color: Colors.grey,
                  ),
                  _AttendanceStat(
                    label: 'Present',
                    value: '${attendance.daysPresent}',
                    color: Colors.green,
                  ),
                  _AttendanceStat(
                    label: 'Absent',
                    value: '${attendance.daysAbsent}',
                    color: Colors.red,
                  ),
                  _AttendanceStat(
                    label: 'Late',
                    value: '${attendance.daysLate}',
                    color: Colors.orange,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: attendance.attendancePercentage / 100,
                  minHeight: 10,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    attendance.attendancePercentage >= 80
                        ? Colors.green
                        : attendance.attendancePercentage >= 60
                            ? Colors.orange
                            : Colors.red,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${attendance.attendancePercentage.toStringAsFixed(1)}% Attendance Rate - ${attendance.attendanceRemark}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildConductSection() {
    final conduct = report.conduct;
    final items = [
      {'label': 'Punctuality', 'value': conduct.punctuality},
      {'label': 'Attentiveness', 'value': conduct.attentiveness},
      {'label': 'Neatness', 'value': conduct.neatness},
      {'label': 'Politeness', 'value': conduct.politeness},
      {'label': 'Honesty', 'value': conduct.honesty},
      {'label': 'Relationship', 'value': conduct.relationshipWithOthers},
      {'label': 'Attitude', 'value': conduct.attitude},
      {'label': 'Sports', 'value': conduct.sportParticipation},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Conduct & Behavior',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: items.map((item) {
            final color = _getConductColor(item['value']!);
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item['label']!,
                    style: TextStyle(color: Colors.grey[700], fontSize: 12),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    item['value']!,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: color,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Color _getConductColor(String value) {
    switch (value.toLowerCase()) {
      case 'excellent':
        return Colors.green;
      case 'very good':
        return Colors.teal;
      case 'good':
        return Colors.blue;
      case 'satisfactory':
      case 'fair':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  Widget _buildRemarksSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Teacher\'s Remarks',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        if (report.classTeacherRemarks.isNotEmpty)
          _RemarkCard(
            title: 'Class Teacher',
            remark: report.classTeacherRemarks,
            icon: Icons.person,
            color: Colors.orange,
          ),
        if (report.classTeacherRemarks.isNotEmpty &&
            report.headTeacherRemarks.isNotEmpty)
          const SizedBox(height: 12),
        if (report.headTeacherRemarks.isNotEmpty)
          _RemarkCard(
            title: 'Head Teacher',
            remark: report.headTeacherRemarks,
            icon: Icons.school,
            color: Colors.indigo,
          ),
        if (report.classTeacherRemarks.isEmpty &&
            report.headTeacherRemarks.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.grey[500]),
                const SizedBox(width: 12),
                Text(
                  'No remarks available',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        if (report.nextTermResumption != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.event, color: Colors.blue),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Next Term Resumption',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      DateFormat('EEEE, MMMM d, yyyy')
                          .format(report.nextTermResumption!),
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildGradingKey() {
    final grades = [
      {'grade': 'A1', 'range': '80-100', 'remark': 'Excellent'},
      {'grade': 'B2', 'range': '75-79', 'remark': 'Very Good'},
      {'grade': 'B3', 'range': '70-74', 'remark': 'Good'},
      {'grade': 'C4', 'range': '65-69', 'remark': 'Credit'},
      {'grade': 'C5', 'range': '60-64', 'remark': 'Credit'},
      {'grade': 'C6', 'range': '55-59', 'remark': 'Credit'},
      {'grade': 'D7', 'range': '50-54', 'remark': 'Pass'},
      {'grade': 'E8', 'range': '45-49', 'remark': 'Pass'},
      {'grade': 'F9', 'range': '0-44', 'remark': 'Fail'},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Grading Key',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: grades.map((g) {
              final color = PdfReportService.getGradeColor(g['grade']!);
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${g['grade']} (${g['range']})',
                  style: TextStyle(fontSize: 11, color: color),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _AttendanceStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _AttendanceStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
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

class _RemarkCard extends StatelessWidget {
  final String title;
  final String remark;
  final IconData icon;
  final Color color;

  const _RemarkCard({
    required this.title,
    required this.remark,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            remark,
            style: TextStyle(color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }
}

class _GenerateReportSheet extends StatefulWidget {
  final Function(String classId, String academicYear, AcademicTerm term)
      onGenerate;

  const _GenerateReportSheet({required this.onGenerate});

  @override
  State<_GenerateReportSheet> createState() => _GenerateReportSheetState();
}

class _GenerateReportSheetState extends State<_GenerateReportSheet> {
  String? selectedClassId;
  String? selectedAcademicYear;
  AcademicTerm selectedTerm = AcademicTerm.first;

  final academicYears = [
    '2024/2025',
    '2023/2024',
    '2022/2023',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Generate Report Cards',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),

          // Academic Year
          DropdownButtonFormField<String>(
            decoration: const InputDecoration(
              labelText: 'Academic Year',
              border: OutlineInputBorder(),
            ),
            initialValue: selectedAcademicYear,
            items: academicYears.map((year) {
              return DropdownMenuItem(value: year, child: Text(year));
            }).toList(),
            onChanged: (value) {
              setState(() => selectedAcademicYear = value);
            },
          ),
          const SizedBox(height: 16),

          // Term
          DropdownButtonFormField<AcademicTerm>(
            decoration: const InputDecoration(
              labelText: 'Term',
              border: OutlineInputBorder(),
            ),
            initialValue: selectedTerm,
            items: AcademicTerm.values.map((term) {
              return DropdownMenuItem(
                value: term,
                child: Text(term == AcademicTerm.first
                    ? 'First Term'
                    : term == AcademicTerm.second
                        ? 'Second Term'
                        : 'Third Term'),
              );
            }).toList(),
            onChanged: (value) {
              setState(() => selectedTerm = value ?? AcademicTerm.first);
            },
          ),
          const SizedBox(height: 24),

          // Info text
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue[700], size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Report cards will be generated for all students in your class based on their recorded grades.',
                    style: TextStyle(color: Colors.blue[700], fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: selectedAcademicYear != null
                  ? () {
                      widget.onGenerate(
                        'default_class_id', // This would come from user's assigned class
                        selectedAcademicYear!,
                        selectedTerm,
                      );
                    }
                  : null,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Generate Reports'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
