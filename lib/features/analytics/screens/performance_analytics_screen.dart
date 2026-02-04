import 'package:flutter/material.dart';
import '../../../data/models/analytics_model.dart';
import '../../../data/repositories/analytics_repository.dart';

class PerformanceAnalyticsScreen extends StatefulWidget {
  final String userId;
  final String userRole;
  final String? studentId;
  final String? classId;

  const PerformanceAnalyticsScreen({
    super.key,
    required this.userId,
    required this.userRole,
    this.studentId,
    this.classId,
  });

  @override
  State<PerformanceAnalyticsScreen> createState() =>
      _PerformanceAnalyticsScreenState();
}

class _PerformanceAnalyticsScreenState
    extends State<PerformanceAnalyticsScreen> {
  final AnalyticsRepository _repository = AnalyticsRepository();

  StudentPerformanceModel? _studentPerformance;
  ClassPerformanceModel? _classPerformance;
  SchoolOverviewModel? _schoolOverview;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      if (widget.userRole == 'student' || widget.studentId != null) {
        _studentPerformance = await _repository.getStudentPerformance(
          widget.studentId ?? widget.userId,
        );
      } else if (widget.userRole == 'teacher' && widget.classId != null) {
        _classPerformance = await _repository.getClassPerformance(
          widget.classId!,
        );
      } else if (widget.userRole == 'admin') {
        _schoolOverview = await _repository.getSchoolOverview();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading analytics: $e')),
        );
      }
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Performance Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_studentPerformance != null)
                      _buildStudentAnalytics(_studentPerformance!),
                    if (_classPerformance != null)
                      _buildClassAnalytics(_classPerformance!),
                    if (_schoolOverview != null)
                      _buildSchoolAnalytics(_schoolOverview!),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStudentAnalytics(StudentPerformanceModel performance) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Card
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: theme.colorScheme.primary,
                      child: Text(
                        performance.studentName.isNotEmpty
                            ? performance.studentName[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            performance.studentName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (performance.className != null)
                            Text(
                              performance.className!,
                              style: TextStyle(
                                color: Colors.grey[600],
                              ),
                            ),
                        ],
                      ),
                    ),
                    _buildTrendBadge(performance.trend),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    _buildStatColumn(
                      'Overall Average',
                      '${performance.overallAverage.toStringAsFixed(1)}%',
                      theme.colorScheme.primary,
                    ),
                    _buildStatColumn(
                      'Class Rank',
                      performance.rankDisplay,
                      Colors.orange,
                    ),
                    _buildStatColumn(
                      'Attendance',
                      '${performance.attendanceRate.toStringAsFixed(1)}%',
                      Colors.green,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Subject Performance
        const Text(
          'Subject Performance',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...performance.subjectScores.entries.map(
          (entry) => _buildSubjectBar(entry.key, entry.value),
        ),
        const SizedBox(height: 24),

        // Progress Chart Placeholder
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Progress Over Time',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 150,
                  child: _buildSimpleChart(performance.progressHistory),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Assignment Stats
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: _buildProgressIndicator(
                    'Assignments Completed',
                    performance.assignmentsCompleted,
                    performance.totalAssignments,
                    Colors.blue,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildClassAnalytics(ClassPerformanceModel performance) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Card
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: theme.colorScheme.primary,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  performance.className,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${performance.totalStudents} Students',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    _buildWhiteStatColumn(
                      'Class Average',
                      '${performance.classAverage.toStringAsFixed(1)}%',
                    ),
                    _buildWhiteStatColumn(
                      'Attendance',
                      '${performance.attendanceRate.toStringAsFixed(1)}%',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Grade Distribution
        const Text(
          'Grade Distribution',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildGradeChip(
                    'A', performance.gradeDistribution.aCount, Colors.green),
                _buildGradeChip(
                    'B', performance.gradeDistribution.bCount, Colors.blue),
                _buildGradeChip(
                    'C', performance.gradeDistribution.cCount, Colors.orange),
                _buildGradeChip('D', performance.gradeDistribution.dCount,
                    Colors.deepOrange),
                _buildGradeChip(
                    'F', performance.gradeDistribution.fCount, Colors.red),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Subject Averages
        const Text(
          'Subject Averages',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...performance.subjectAverages.entries.map(
          (entry) => _buildSubjectBar(entry.key, entry.value),
        ),
        const SizedBox(height: 24),

        // Top Students
        if (performance.topStudents.isNotEmpty) ...[
          const Text(
            'Top Performers',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...performance.topStudents.take(5).toList().asMap().entries.map(
                (entry) => _buildStudentRankCard(
                  entry.value,
                  entry.key + 1,
                  Colors.green,
                ),
              ),
        ],
        const SizedBox(height: 16),

        // Needs Attention
        if (performance.needsAttention.isNotEmpty) ...[
          const Text(
            'Needs Attention',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...performance.needsAttention.take(5).map(
                (student) => _buildStudentRankCard(
                  student,
                  null,
                  Colors.orange,
                ),
              ),
        ],
      ],
    );
  }

  Widget _buildSchoolAnalytics(SchoolOverviewModel overview) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Stats Grid
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: [
            _buildOverviewCard(
              'Total Students',
              overview.totalStudents.toString(),
              Icons.people,
              Colors.blue,
            ),
            _buildOverviewCard(
              'Total Teachers',
              overview.totalTeachers.toString(),
              Icons.school,
              Colors.green,
            ),
            _buildOverviewCard(
              'Overall Average',
              '${overview.overallAverage.toStringAsFixed(1)}%',
              Icons.trending_up,
              Colors.orange,
            ),
            _buildOverviewCard(
              'Attendance Rate',
              '${overview.attendanceRate.toStringAsFixed(1)}%',
              Icons.check_circle,
              Colors.purple,
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Payment Collection
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Fee Collection',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                LinearProgressIndicator(
                  value: overview.paymentCollectionRate / 100,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation(
                    overview.paymentCollectionRate >= 80
                        ? Colors.green
                        : overview.paymentCollectionRate >= 60
                            ? Colors.orange
                            : Colors.red,
                  ),
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(6),
                ),
                const SizedBox(height: 8),
                Text(
                  '${overview.paymentCollectionRate.toStringAsFixed(1)}% Collected',
                  style: TextStyle(
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Monthly Trend
        const Text(
          'Performance Trend',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              height: 200,
              child: _buildSimpleChart(overview.monthlyTrend),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatColumn(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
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
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildWhiteStatColumn(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.8),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTrendBadge(PerformanceTrend trend) {
    Color color;
    IconData icon;

    switch (trend) {
      case PerformanceTrend.improving:
        color = Colors.green;
        icon = Icons.trending_up;
        break;
      case PerformanceTrend.stable:
        color = Colors.blue;
        icon = Icons.trending_flat;
        break;
      case PerformanceTrend.declining:
        color = Colors.red;
        icon = Icons.trending_down;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 4),
          Text(
            trend.displayName,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectBar(String subject, double score) {
    Color color;
    if (score >= 80) {
      color = Colors.green;
    } else if (score >= 70) {
      color = Colors.blue;
    } else if (score >= 60) {
      color = Colors.orange;
    } else if (score >= 50) {
      color = Colors.deepOrange;
    } else {
      color = Colors.red;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                subject,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              Text(
                '${score.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: score / 100,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation(color),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }

  Widget _buildGradeChip(String grade, int count, Color color) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              grade,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$count',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildStudentRankCard(
    StudentPerformanceModel student,
    int? rank,
    Color accentColor,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: accentColor.withValues(alpha: 0.1),
          child: rank != null
              ? Text(
                  '#$rank',
                  style: TextStyle(
                    color: accentColor,
                    fontWeight: FontWeight.bold,
                  ),
                )
              : Icon(
                  Icons.warning,
                  color: accentColor,
                ),
        ),
        title: Text(student.studentName),
        trailing: Text(
          '${student.overallAverage.toStringAsFixed(1)}%',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: accentColor,
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const Spacer(),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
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
        ),
      ),
    );
  }

  Widget _buildProgressIndicator(
    String label,
    int completed,
    int total,
    Color color,
  ) {
    final percentage = total > 0 ? (completed / total) * 100 : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: LinearProgressIndicator(
                value: percentage / 100,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation(color),
                minHeight: 10,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '$completed / $total',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSimpleChart(List<PerformanceDataPoint> data) {
    if (data.isEmpty) {
      return const Center(child: Text('No data available'));
    }

    return CustomPaint(
      painter: _SimpleChartPainter(
        data: data,
        primaryColor: Theme.of(context).colorScheme.primary,
      ),
      size: Size.infinite,
    );
  }
}

class _SimpleChartPainter extends CustomPainter {
  final List<PerformanceDataPoint> data;
  final Color primaryColor;

  _SimpleChartPainter({
    required this.data,
    required this.primaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = primaryColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;

    final dotPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.fill;

    final path = Path();
    final fillPath = Path();

    final maxValue = data.map((e) => e.value).reduce((a, b) => a > b ? a : b);
    final minValue = data.map((e) => e.value).reduce((a, b) => a < b ? a : b);
    final range = maxValue - minValue > 0 ? maxValue - minValue : 1;

    final stepX = size.width / (data.length - 1);

    for (int i = 0; i < data.length; i++) {
      final x = i * stepX;
      final y = size.height -
          ((data[i].value - minValue) / range * size.height * 0.8) -
          size.height * 0.1;

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }

      // Draw dot
      canvas.drawCircle(Offset(x, y), 4, dotPaint);
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
