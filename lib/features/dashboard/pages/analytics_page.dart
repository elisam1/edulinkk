import 'package:flutter/material.dart';
import '../../../core/theme/modern_theme.dart';

/// Analytics page content
class AnalyticsPage extends StatelessWidget {
  final bool isMobile;
  final EdgeInsets padding;
  final VoidCallback onGenerateReport;

  const AnalyticsPage({
    super.key,
    required this.isMobile,
    required this.padding,
    required this.onGenerateReport,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPageHeader(
              'Analytics & Reports', 'View performance metrics and insights'),
          const SizedBox(height: 24),

          // Key Metrics
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: isMobile ? 2 : 4,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.5,
            children: [
              _buildAnalyticCard(
                  'Avg. Attendance', '91%', '+2%', ModernTheme.success),
              _buildAnalyticCard(
                  'Pass Rate', '87%', '+5%', ModernTheme.primaryBlue),
              _buildAnalyticCard(
                  'Teacher Ratio', '1:26', '-', ModernTheme.accentTeal),
              _buildAnalyticCard(
                  'Library Usage', '68%', '+12%', ModernTheme.primaryPurple),
            ],
          ),
          const SizedBox(height: 24),

          // Attendance Chart
          _buildSectionCard(
            title: 'Monthly Attendance Trend',
            child: _buildAttendanceChart(),
          ),
          const SizedBox(height: 24),

          // Subject Performance
          _buildSectionCard(
            title: 'Subject Performance',
            child: _buildSubjectPerformance(),
          ),
          const SizedBox(height: 24),

          // Grade Distribution
          _buildSectionCard(
            title: 'Grade Distribution',
            child: _buildGradeDistribution(),
          ),
          const SizedBox(height: 24),

          // Recent Reports
          _buildSectionCard(
            title: 'Recent Reports',
            trailing: TextButton(
              onPressed: onGenerateReport,
              child: const Text('Generate New'),
            ),
            child: Column(
              children: [
                _buildReportItem(context, 'Term 1 Attendance Report',
                    'Generated Dec 15, 2025', Icons.fact_check),
                _buildReportItem(context, 'Academic Performance Q3',
                    'Generated Nov 30, 2025', Icons.trending_up),
                _buildReportItem(context, 'Library Usage Statistics',
                    'Generated Nov 20, 2025', Icons.menu_book),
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

  Widget _buildAnalyticCard(
      String title, String value, String change, Color color) {
    final isPositive = change.startsWith('+');
    final showTrend = change != '-';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              const Spacer(),
              if (showTrend)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isPositive
                        ? ModernTheme.success.withAlpha(25)
                        : ModernTheme.error.withAlpha(25),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    change,
                    style: TextStyle(
                      color:
                          isPositive ? ModernTheme.success : ModernTheme.error,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceChart() {
    final data = [
      {'month': 'Sep', 'value': 92},
      {'month': 'Oct', 'value': 88},
      {'month': 'Nov', 'value': 95},
      {'month': 'Dec', 'value': 90},
      {'month': 'Jan', 'value': 93},
      {'month': 'Feb', 'value': 91},
    ];

    return Container(
      height: 200,
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: data.map((item) {
          final percentage = (item['value'] as int) / 100;
          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                '${item['value']}%',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: 40,
                height: 140 * percentage,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      ModernTheme.primaryBlue,
                      ModernTheme.primaryBlue.withAlpha(179),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item['month'] as String,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSubjectPerformance() {
    final subjects = [
      {'name': 'Mathematics', 'score': 78, 'color': ModernTheme.primaryBlue},
      {'name': 'English', 'score': 82, 'color': ModernTheme.warning},
      {'name': 'Science', 'score': 85, 'color': ModernTheme.success},
      {'name': 'Social Studies', 'score': 76, 'color': ModernTheme.warning},
      {'name': 'ICT', 'score': 88, 'color': ModernTheme.accentTeal},
    ];

    return Column(
      children: subjects.map((subject) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    subject['name'] as String,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  Text(
                    '${subject['score']}%',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: subject['color'] as Color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (subject['score'] as int) / 100,
                  backgroundColor: Colors.grey.shade200,
                  valueColor:
                      AlwaysStoppedAnimation<Color>(subject['color'] as Color),
                  minHeight: 8,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildGradeDistribution() {
    final grades = [
      {'grade': 'A', 'count': 45, 'color': ModernTheme.success},
      {'grade': 'B', 'count': 78, 'color': ModernTheme.primaryBlue},
      {'grade': 'C', 'count': 56, 'color': ModernTheme.warning},
      {'grade': 'D', 'count': 23, 'color': ModernTheme.warning},
      {'grade': 'F', 'count': 8, 'color': ModernTheme.error},
    ];
    final total = grades.fold<int>(0, (sum, g) => sum + (g['count'] as int));

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 32,
            child: Row(
              children: grades.map((grade) {
                final percentage = (grade['count'] as int) / total;
                return Expanded(
                  flex: grade['count'] as int,
                  child: Container(
                    color: grade['color'] as Color,
                    alignment: Alignment.center,
                    child: percentage > 0.1
                        ? Text(
                            grade['grade'] as String,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          )
                        : null,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: grades.map((grade) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: grade['color'] as Color,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${grade['grade']}: ${grade['count']} students',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildReportItem(
      BuildContext context, String title, String date, IconData icon) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: ModernTheme.primaryBlue.withAlpha(26),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: ModernTheme.primaryBlue),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(date,
          style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
      trailing: IconButton(
        icon: const Icon(Icons.download),
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Downloading $title...')),
          );
        },
      ),
    );
  }
}
