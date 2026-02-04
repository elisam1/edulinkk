import 'package:flutter/material.dart';
import '../../../core/theme/modern_theme.dart';

/// Side navigation widget for desktop and tablet layouts
class SideNavigation extends StatelessWidget {
  final bool isExpanded;
  final int selectedIndex;
  final List<Map<String, dynamic>> navItems;
  final String userName;
  final String userRole;
  final String userInitials;
  final ValueChanged<int> onItemSelected;
  final VoidCallback onLogout;

  const SideNavigation({
    super.key,
    required this.isExpanded,
    required this.selectedIndex,
    required this.navItems,
    required this.userName,
    required this.userRole,
    required this.userInitials,
    required this.onItemSelected,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: isExpanded ? 280 : 80,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 20,
            offset: const Offset(4, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          // Logo Section
          _buildLogo(),
          const SizedBox(height: 16),
          // Navigation Items
          Expanded(child: _buildNavItems()),
          // User Profile Section
          _buildUserProfile(),
        ],
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      height: 80,
      padding: EdgeInsets.symmetric(horizontal: isExpanded ? 24 : 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: ModernTheme.primaryGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.school_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          if (isExpanded) ...[
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'EduLink',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F2937),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNavItems() {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: isExpanded ? 16 : 12),
      itemCount: navItems.length,
      itemBuilder: (context, index) {
        final item = navItems[index];
        final isSelected = selectedIndex == index;

        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => onItemSelected(index),
              borderRadius: BorderRadius.circular(14),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(
                  horizontal: isExpanded ? 16 : 0,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  gradient: isSelected ? ModernTheme.primaryGradient : null,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: isExpanded
                      ? MainAxisAlignment.start
                      : MainAxisAlignment.center,
                  children: [
                    Icon(
                      item['icon'] as IconData,
                      color: isSelected ? Colors.white : Colors.grey.shade600,
                      size: 24,
                    ),
                    if (isExpanded) ...[
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          item['label'] as String,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : Colors.grey.shade700,
                          ),
                        ),
                      ),
                      if (item['badge'] != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white.withAlpha(50)
                                : ModernTheme.error,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            item['badge'] as String,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildUserProfile() {
    return Container(
      padding: EdgeInsets.all(isExpanded ? 20 : 12),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: isExpanded ? 20 : 18,
            backgroundColor: ModernTheme.primaryBlue,
            child: Text(
              userInitials,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (isExpanded) ...[
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    userName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    userRole,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onLogout,
              icon: Icon(
                Icons.logout_rounded,
                color: Colors.grey.shade600,
                size: 20,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
