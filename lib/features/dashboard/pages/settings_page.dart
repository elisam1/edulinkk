import 'package:flutter/material.dart';
import '../../../core/theme/modern_theme.dart';

/// Settings page content
class SettingsPage extends StatelessWidget {
  final bool isMobile;
  final EdgeInsets padding;
  final VoidCallback onLogout;
  final VoidCallback onChangePassword;
  final VoidCallback onNotificationSettings;
  final VoidCallback onLanguageSelector;
  final VoidCallback onThemeSelector;
  final VoidCallback onOfflineDataManager;
  final VoidCallback onHelpCenter;
  final VoidCallback onAbout;
  final String currentLanguage;
  final String currentTheme;

  const SettingsPage({
    super.key,
    required this.isMobile,
    required this.padding,
    required this.onLogout,
    required this.onChangePassword,
    required this.onNotificationSettings,
    required this.onLanguageSelector,
    required this.onThemeSelector,
    required this.onOfflineDataManager,
    required this.onHelpCenter,
    required this.onAbout,
    required this.currentLanguage,
    required this.currentTheme,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPageHeader('Settings', 'Manage your preferences'),
          const SizedBox(height: 24),

          _buildSectionCard(
            title: 'Account',
            child: Column(
              children: [
                _buildSettingsItem(
                  Icons.person_outline,
                  'Profile',
                  'Edit your profile information',
                  () => Navigator.pushNamed(context, '/profile'),
                ),
                _buildSettingsItem(
                  Icons.lock_outline,
                  'Password',
                  'Change your password',
                  onChangePassword,
                ),
                _buildSettingsItem(
                  Icons.notifications_outlined,
                  'Notifications',
                  'Manage notification preferences',
                  onNotificationSettings,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          _buildSectionCard(
            title: 'App Settings',
            child: Column(
              children: [
                _buildSettingsItem(
                  Icons.language,
                  'Language',
                  currentLanguage,
                  onLanguageSelector,
                ),
                _buildSettingsItem(
                  Icons.dark_mode_outlined,
                  'Theme',
                  currentTheme,
                  onThemeSelector,
                ),
                _buildSettingsItem(
                  Icons.download_outlined,
                  'Offline Data',
                  'Manage downloaded content',
                  onOfflineDataManager,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          _buildSectionCard(
            title: 'Support',
            child: Column(
              children: [
                _buildSettingsItem(
                  Icons.help_outline,
                  'Help Center',
                  'Get help and FAQs',
                  onHelpCenter,
                ),
                _buildSettingsItem(
                  Icons.info_outline,
                  'About',
                  'App version 1.0.0',
                  onAbout,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Logout Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onLogout,
              icon: const Icon(Icons.logout, color: ModernTheme.error),
              label: const Text('Log Out',
                  style: TextStyle(color: ModernTheme.error)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: const BorderSide(color: ModernTheme.error),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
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
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildSettingsItem(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: ModernTheme.primaryBlue.withAlpha(25),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: ModernTheme.primaryBlue, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }
}
