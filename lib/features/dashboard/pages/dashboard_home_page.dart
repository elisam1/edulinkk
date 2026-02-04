import 'package:flutter/material.dart';
import '../widgets/stats_section.dart';
import '../widgets/quick_actions_section.dart';
import '../widgets/recent_activity_section.dart';
import '../widgets/schedule_card.dart';

/// Dashboard home page content
class DashboardHomePage extends StatelessWidget {
  final String role;
  final bool isMobile;
  final EdgeInsets padding;
  final List<Map<String, dynamic>> stats;
  final Function(String) onQuickAction;

  const DashboardHomePage({
    super.key,
    required this.role,
    required this.isMobile,
    required this.padding,
    required this.stats,
    required this.onQuickAction,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Stats Cards
          StatsSection(stats: stats, isMobile: isMobile),
          const SizedBox(height: 32),

          // Quick Actions
          QuickActionsSection(
            role: role,
            isMobile: isMobile,
            onActionTap: onQuickAction,
          ),
          const SizedBox(height: 32),

          // Recent Activity & Schedule
          isMobile
              ? Column(
                  children: [
                    RecentActivitySection(role: role),
                    const SizedBox(height: 24),
                    ScheduleCard(role: role),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: RecentActivitySection(role: role)),
                    const SizedBox(width: 24),
                    Expanded(flex: 2, child: ScheduleCard(role: role)),
                  ],
                ),
        ],
      ),
    );
  }
}
