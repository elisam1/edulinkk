import 'package:flutter/material.dart';
import '../../../core/theme/modern_theme.dart';

/// Top bar widget for the dashboard
class DashboardTopBar extends StatelessWidget {
  final bool isMobile;
  final String pageTitle;
  final String greeting;
  final String userInitials;
  final VoidCallback onSearchPressed;
  final VoidCallback onNotificationsPressed;
  final int notificationCount;

  const DashboardTopBar({
    super.key,
    required this.isMobile,
    required this.pageTitle,
    required this.greeting,
    required this.userInitials,
    required this.onSearchPressed,
    required this.onNotificationsPressed,
    this.notificationCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 32),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (isMobile) _buildMobileLogo(),
          if (isMobile) const SizedBox(width: 12),
          _buildTitle(),
          _buildSearchButton(),
          const SizedBox(width: 8),
          _buildNotificationButton(),
          if (!isMobile) ...[
            const SizedBox(width: 16),
            _buildAvatar(),
          ],
        ],
      ),
    );
  }

  Widget _buildMobileLogo() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        gradient: ModernTheme.primaryGradient,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(
        Icons.school_rounded,
        color: Colors.white,
        size: 20,
      ),
    );
  }

  Widget _buildTitle() {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            pageTitle,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1F2937),
            ),
          ),
          Text(
            greeting,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchButton() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: IconButton(
        onPressed: onSearchPressed,
        icon: Icon(Icons.search_rounded, color: Colors.grey.shade700),
        tooltip: 'Search',
      ),
    );
  }

  Widget _buildNotificationButton() {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            onPressed: onNotificationsPressed,
            icon: Icon(Icons.notifications_none_rounded,
                color: Colors.grey.shade700),
          ),
        ),
        if (notificationCount > 0)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: ModernTheme.error,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildAvatar() {
    return CircleAvatar(
      radius: 18,
      backgroundColor: ModernTheme.primaryBlue,
      child: Text(
        userInitials,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    );
  }
}
