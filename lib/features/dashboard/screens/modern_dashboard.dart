import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/modern_theme.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/dashboard_repository.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/screens/modern_login_screen.dart';
import '../../theme/cubit/theme_cubit.dart';
import '../../localization/cubit/language_cubit.dart';
import '../../attendance/screens/qr_attendance_screen.dart';
import '../../notifications/screens/notifications_screen.dart';
import '../../notifications/bloc/notification_bloc.dart';
import '../../notifications/bloc/notification_event.dart';
import '../../library/screens/kindle_library_screen.dart';
import '../../quiz/screens/modern_quizzes_screen.dart';
import '../../messages/screens/messages_screen.dart';

/// Modern Dashboard with responsive design and role-based navigation
class ModernDashboard extends StatefulWidget {
  final bool demoMode;
  final String demoRole;

  const ModernDashboard({
    super.key,
    this.demoMode = false,
    this.demoRole = 'teacher',
  });

  @override
  State<ModernDashboard> createState() => _ModernDashboardState();
}

class _ModernDashboardState extends State<ModernDashboard> {
  int _selectedIndex = 0;

  // Repository for database operations
  final DashboardRepository _repository = DashboardRepository();

  // Loaded data from database
  List<Map<String, dynamic>> _parentChildren = [];
  List<Map<String, dynamic>> _teacherClasses = [];
  List<Map<String, dynamic>> _classStudents = [];
  bool _isLoading = true;
  String? _loadedClassId;

  @override
  void initState() {
    super.initState();
    // Data will be loaded after build when we have context for auth state
  }

  void _loadDataForRole(BuildContext context) async {
    if (!_isLoading) return; // Already loaded

    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) return;

    final user = authState.user;

    try {
      if (user.role == 'parent') {
        final children = await _repository.getParentChildren(user.id);
        if (mounted) {
          setState(() {
            _parentChildren = children;
            _isLoading = false;
          });
        }
      } else if (user.role == 'teacher') {
        final classes = await _repository.getTeacherClasses(user.id);
        if (mounted) {
          setState(() {
            _teacherClasses = classes
                .map((c) => {
                      'id': c.id,
                      'name':
                          '${c.name}${c.section != null ? ' - ${c.section}' : ''}',
                    })
                .toList();
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    } catch (e) {
      debugPrint('Error loading dashboard data: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _loadClassStudents(String classId) async {
    if (_loadedClassId == classId) return;

    try {
      final students = await _repository.getStudentsByClass(classId);
      if (mounted) {
        setState(() {
          _classStudents = students
              .map((s) => {
                    'id': s.id,
                    'name': s.fullName,
                    'rollNo': s.studentNumber,
                  })
              .toList();
          _loadedClassId = classId;
        });
      }
    } catch (e) {
      debugPrint('Error loading class students: $e');
    }
  }

  // Get current user from BLoC or use demo mode
  String _getCurrentRole(BuildContext context, {bool listen = true}) {
    if (widget.demoMode) return widget.demoRole;
    final state = listen
        ? context.watch<AuthBloc>().state
        : context.read<AuthBloc>().state;
    if (state is AuthAuthenticated) {
      return state.user.role;
    }
    return 'student';
  }

  String _getCurrentUserName(BuildContext context, {bool listen = true}) {
    if (widget.demoMode) return 'Demo User';
    final state = listen
        ? context.watch<AuthBloc>().state
        : context.read<AuthBloc>().state;
    if (state is AuthAuthenticated) {
      return state.user.fullName;
    }
    return 'User';
  }

  // ignore: unused_element - keeping for future role-specific UI features
  UserModel? _getCurrentUser(BuildContext context) {
    final state = context.watch<AuthBloc>().state;
    if (state is AuthAuthenticated) {
      return state.user;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    // Trigger data loading if not already loaded
    if (_isLoading && !widget.demoMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadDataForRole(context);
      });
    }

    final isDesktop = Responsive.isDesktop(context);
    final isTablet = Responsive.isTablet(context);
    // Role is used for future role-based dashboard customization
    final _ = _getCurrentRole(context);

    return Scaffold(
      body: Row(
        children: [
          // Side Navigation (Desktop & Tablet)
          if (isDesktop || isTablet) _buildSideNavigation(context, isDesktop),

          // Main Content
          Expanded(
            child: Column(
              children: [
                // Top App Bar
                _buildTopBar(context),

                // Demo Banner
                if (widget.demoMode) _buildDemoBanner(context),

                // Content Area
                Expanded(
                  child: _buildContent(context),
                ),
              ],
            ),
          ),
        ],
      ),
      // Bottom Navigation (Mobile)
      bottomNavigationBar:
          Responsive.isMobile(context) ? _buildBottomNavigation(context) : null,
      // FAB
      floatingActionButton: _buildFAB(context),
    );
  }

  Widget _buildSideNavigation(BuildContext context, bool isExpanded) {
    final navItems = _getNavItems(context);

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
          Container(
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
                  Expanded(
                    child: Text(
                      'EduLink',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Navigation Items
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: isExpanded ? 16 : 12),
              itemCount: navItems.length,
              itemBuilder: (context, index) {
                final item = navItems[index];
                final isSelected = _selectedIndex == index;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => setState(() => _selectedIndex = index),
                      borderRadius: BorderRadius.circular(14),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: EdgeInsets.symmetric(
                          horizontal: isExpanded ? 16 : 0,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          gradient:
                              isSelected ? ModernTheme.primaryGradient : null,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisAlignment: isExpanded
                              ? MainAxisAlignment.start
                              : MainAxisAlignment.center,
                          children: [
                            Icon(
                              item['icon'] as IconData,
                              color: isSelected
                                  ? Colors.white
                                  : Colors.grey.shade600,
                              size: 24,
                            ),
                            if (isExpanded) ...[
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  item['label'] as String,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? Colors.white
                                        : context.textSecondary,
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
                                    style: TextStyle(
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
            ),
          ),

          // User Profile Section
          Container(
            padding: EdgeInsets.all(isExpanded ? 16 : 8),
            margin: EdgeInsets.all(isExpanded ? 16 : 8),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(16),
            ),
            child: isExpanded
                ? Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: ModernTheme.primaryBlue,
                        child: Text(
                          _getUserInitials(context),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getCurrentUserName(context),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              _getRoleDisplayName(context),
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _handleLogout,
                        icon: Icon(
                          Icons.logout_rounded,
                          color: Colors.grey.shade600,
                          size: 20,
                        ),
                      ),
                    ],
                  )
                : Center(
                    child: GestureDetector(
                      onTap: _handleLogout,
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: ModernTheme.primaryBlue,
                        child: Text(
                          _getUserInitials(context),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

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
          if (isMobile)
            Container(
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
            ),

          if (isMobile) const SizedBox(width: 12),

          // Page Title
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getPageTitle(context),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
                Text(
                  _getGreeting(),
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),

          // Search Button
          _buildSearchButton(),
          const SizedBox(width: 8),

          // Notifications
          Stack(
            children: [
              _buildIconButton(
                Icons.notifications_none_rounded,
                onPressed: () => _showNotificationsScreen(context),
              ),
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
          ),

          if (!isMobile) ...[
            const SizedBox(width: 16),

            // User Avatar (only for desktop/tablet since side nav has it on expanded)
            if (!Responsive.isDesktop(context))
              CircleAvatar(
                radius: 18,
                backgroundColor: ModernTheme.primaryBlue,
                child: Text(
                  _getRoleInitials(context),
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
          ],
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
        onPressed: () => _showGlobalSearch(),
        icon: Icon(Icons.search_rounded, color: Colors.grey.shade700),
        tooltip: 'Search',
      ),
    );
  }

  Widget _buildIconButton(IconData icon, {VoidCallback? onPressed}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: IconButton(
        onPressed: onPressed ?? () {},
        icon: Icon(icon, color: Colors.grey.shade700),
      ),
    );
  }

  // Search functionality
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearching = false;

  void _showGlobalSearch() {
    _searchController.clear();
    _searchResults = [];
    _isSearching = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return DraggableScrollableSheet(
            initialChildSize: 0.9,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            builder: (context, scrollController) => Container(
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                children: [
                  // Handle
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  // Search Header - Wrapped in flexible container
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Search',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Search Input
                        Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(10),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _searchController,
                            autofocus: true,
                            decoration: InputDecoration(
                              hintText: 'Search students, classes, books...',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear),
                                      onPressed: () {
                                        _searchController.clear();
                                        setModalState(() {
                                          _searchResults = [];
                                          _isSearching = false;
                                        });
                                      },
                                    )
                                  : null,
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 14),
                            ),
                            onChanged: (value) {
                              setModalState(() {
                                _isSearching = value.isNotEmpty;
                                _searchResults = _performSearch(value);
                              });
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Filter Chips
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildSearchFilterChip(
                                  'All', true, setModalState),
                              _buildSearchFilterChip(
                                  'Students', false, setModalState),
                              _buildSearchFilterChip(
                                  'Teachers', false, setModalState),
                              _buildSearchFilterChip(
                                  'Classes', false, setModalState),
                              _buildSearchFilterChip(
                                  'Library', false, setModalState),
                              _buildSearchFilterChip(
                                  'Messages', false, setModalState),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Search Results
                  Expanded(
                    child: _isSearching
                        ? _searchResults.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.search_off_rounded,
                                      size: 64,
                                      color: Colors.grey.shade300,
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'No results found',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                controller: scrollController,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 24),
                                itemCount: _searchResults.length,
                                itemBuilder: (context, index) {
                                  final result = _searchResults[index];
                                  return _buildSearchResultItem(
                                      result, context);
                                },
                              )
                        : _buildRecentSearches(scrollController, setModalState),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchFilterChip(
      String label, bool isSelected, StateSetter setModalState) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          // Handle filter selection
        },
        backgroundColor: Colors.grey.shade100,
        selectedColor: ModernTheme.primaryBlue.withAlpha(30),
        checkmarkColor: ModernTheme.primaryBlue,
        labelStyle: TextStyle(
          color: isSelected ? ModernTheme.primaryBlue : context.textSecondary,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildRecentSearches(
      ScrollController scrollController, StateSetter setModalState) {
    final recentSearches = [
      {'query': 'Mathematics Class 5', 'type': 'classes'},
      {'query': 'John Smith', 'type': 'students'},
      {'query': 'Introduction to Physics', 'type': 'library'},
    ];

    final quickLinks = [
      {
        'title': 'Mark Attendance',
        'icon': Icons.fact_check,
        'action': 'attendance'
      },
      {'title': 'Send Message', 'icon': Icons.message, 'action': 'messages'},
      {'title': 'Browse Library', 'icon': Icons.menu_book, 'action': 'library'},
      {
        'title': 'View Report Card',
        'icon': Icons.assessment,
        'action': 'reportcard'
      },
    ];

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      children: [
        if (recentSearches.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Searches',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: context.textSecondary,
                ),
              ),
              TextButton(
                onPressed: () {
                  // Clear recent searches
                },
                child: const Text('Clear'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...recentSearches.map((search) => ListTile(
                leading: Icon(
                  Icons.history,
                  color: Colors.grey.shade400,
                ),
                title: Text(search['query'] as String),
                trailing: Icon(
                  Icons.north_west,
                  size: 18,
                  color: Colors.grey.shade400,
                ),
                onTap: () {
                  _searchController.text = search['query'] as String;
                  setModalState(() {
                    _isSearching = true;
                    _searchResults = _performSearch(search['query'] as String);
                  });
                },
              )),
          const SizedBox(height: 24),
        ],
        Text(
          'Quick Links',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: context.textSecondary,
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2.5,
          ),
          itemCount: quickLinks.length,
          itemBuilder: (context, index) {
            final link = quickLinks[index];
            return InkWell(
              onTap: () {
                Navigator.pop(context);
                _handleQuickLink(link['action'] as String);
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      link['icon'] as IconData,
                      color: ModernTheme.primaryBlue,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        link['title'] as String,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  void _handleQuickLink(String action) {
    switch (action) {
      case 'attendance':
        final navItems = _getNavItems(context);
        final attendanceIndex =
            navItems.indexWhere((item) => item['label'] == 'Attendance');
        if (attendanceIndex != -1) {
          setState(() => _selectedIndex = attendanceIndex);
        }
        break;
      case 'messages':
        final navItems = _getNavItems(context);
        final messagesIndex =
            navItems.indexWhere((item) => item['label'] == 'Messages');
        if (messagesIndex != -1) {
          setState(() => _selectedIndex = messagesIndex);
        }
        break;
      case 'library':
        final navItems = _getNavItems(context);
        final libraryIndex =
            navItems.indexWhere((item) => item['label'] == 'Library');
        if (libraryIndex != -1) {
          setState(() => _selectedIndex = libraryIndex);
        }
        break;
      case 'reportcard':
        final navItems = _getNavItems(context);
        final reportIndex =
            navItems.indexWhere((item) => item['label'] == 'Report Card');
        if (reportIndex != -1) {
          setState(() => _selectedIndex = reportIndex);
        }
        break;
    }
  }

  List<Map<String, dynamic>> _performSearch(String query) {
    if (query.isEmpty) return [];

    final lowerQuery = query.toLowerCase();
    List<Map<String, dynamic>> results = [];

    // Search students
    final students = _getAllSearchableStudents();
    for (final student in students) {
      if ((student['name'] as String).toLowerCase().contains(lowerQuery) ||
          (student['class'] as String).toLowerCase().contains(lowerQuery)) {
        results.add({
          'type': 'student',
          'icon': Icons.person,
          'color': ModernTheme.primaryBlue,
          'title': student['name'],
          'subtitle': student['class'],
          'data': student,
        });
      }
    }

    // Search classes
    final classes = _getAllSearchableClasses();
    for (final classItem in classes) {
      if ((classItem['name'] as String).toLowerCase().contains(lowerQuery)) {
        results.add({
          'type': 'class',
          'icon': Icons.class_outlined,
          'color': ModernTheme.accentTeal,
          'title': classItem['name'],
          'subtitle': '${classItem['students']} students',
          'data': classItem,
        });
      }
    }

    // Search library books
    final books = _getAllSearchableBooks();
    for (final book in books) {
      if ((book['title'] as String).toLowerCase().contains(lowerQuery) ||
          (book['subject'] as String).toLowerCase().contains(lowerQuery)) {
        results.add({
          'type': 'book',
          'icon': Icons.menu_book,
          'color': ModernTheme.primaryPurple,
          'title': book['title'],
          'subtitle': book['subject'],
          'data': book,
        });
      }
    }

    // Search teachers
    final teachers = _getAllSearchableTeachers();
    for (final teacher in teachers) {
      if ((teacher['name'] as String).toLowerCase().contains(lowerQuery) ||
          (teacher['subject'] as String).toLowerCase().contains(lowerQuery)) {
        results.add({
          'type': 'teacher',
          'icon': Icons.school,
          'color': ModernTheme.success,
          'title': teacher['name'],
          'subtitle': teacher['subject'],
          'data': teacher,
        });
      }
    }

    return results;
  }

  Widget _buildSearchResultItem(
      Map<String, dynamic> result, BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        _handleSearchResultTap(result);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: (result['color'] as Color).withAlpha(20),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                result['icon'] as IconData,
                color: result['color'] as Color,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    result['title'] as String,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    result['subtitle'] as String,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _getResultTypeName(result['type'] as String),
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getResultTypeName(String type) {
    switch (type) {
      case 'student':
        return 'Student';
      case 'class':
        return 'Class';
      case 'book':
        return 'Book';
      case 'teacher':
        return 'Teacher';
      default:
        return type;
    }
  }

  void _handleSearchResultTap(Map<String, dynamic> result) {
    final type = result['type'] as String;
    switch (type) {
      case 'student':
        // Navigate to student view
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Viewing ${result['title']}')),
        );
        break;
      case 'class':
        // Navigate to class
        final navItems = _getNavItems(context);
        final attendanceIndex =
            navItems.indexWhere((item) => item['label'] == 'Attendance');
        if (attendanceIndex != -1) {
          setState(() => _selectedIndex = attendanceIndex);
        }
        break;
      case 'book':
        // Navigate to library
        final navItems = _getNavItems(context);
        final libraryIndex =
            navItems.indexWhere((item) => item['label'] == 'Library');
        if (libraryIndex != -1) {
          setState(() => _selectedIndex = libraryIndex);
        }
        break;
      case 'teacher':
        // Navigate to messages
        final navItems = _getNavItems(context);
        final messagesIndex =
            navItems.indexWhere((item) => item['label'] == 'Messages');
        if (messagesIndex != -1) {
          setState(() => _selectedIndex = messagesIndex);
        }
        break;
    }
  }

  // Searchable data (TODO: Replace with database queries)
  List<Map<String, dynamic>> _getAllSearchableStudents() {
    // Return loaded students for teachers
    if (_classStudents.isNotEmpty) {
      return _classStudents
          .map((s) => {
                'id': s['id'],
                'name': s['name'],
                'class': 'Class',
              })
          .toList();
    }
    // Return children for parents
    if (_parentChildren.isNotEmpty) {
      return _parentChildren
          .map((c) => {
                'id': c['id'],
                'name': c['name'],
                'class': c['class'] ?? '',
              })
          .toList();
    }
    // Fallback demo data
    return [
      {'id': '1', 'name': 'Kwame Asante', 'class': 'Class 5A'},
      {'id': '2', 'name': 'Abena Osei', 'class': 'Class 5A'},
      {'id': '3', 'name': 'Kofi Mensah', 'class': 'Class 5B'},
      {'id': '4', 'name': 'Ama Adjei', 'class': 'Class 6A'},
      {'id': '5', 'name': 'Yaw Boateng', 'class': 'Class 4A'},
      {'id': '6', 'name': 'Akosua Mensah', 'class': 'Class 3B'},
      {'id': '7', 'name': 'John Smith', 'class': 'Class 5A'},
      {'id': '8', 'name': 'Mary Johnson', 'class': 'Class 6B'},
    ];
  }

  List<Map<String, dynamic>> _getAllSearchableClasses() {
    // Return loaded classes for teachers
    if (_teacherClasses.isNotEmpty) {
      return _teacherClasses
          .map((c) => {
                'id': c['id'],
                'name': c['name'],
                'students': 0, // Count not available without additional query
              })
          .toList();
    }
    // Fallback demo data
    return [
      {'id': '1', 'name': 'Class 5A - Mathematics', 'students': 32},
      {'id': '2', 'name': 'Class 5B - Mathematics', 'students': 30},
      {'id': '3', 'name': 'Class 6A - Science', 'students': 28},
      {'id': '4', 'name': 'Class 4A - English', 'students': 31},
      {'id': '5', 'name': 'Class 3B - Social Studies', 'students': 29},
    ];
  }

  List<Map<String, dynamic>> _getAllSearchableBooks() {
    return [
      {'id': '1', 'title': 'Introduction to Algebra', 'subject': 'Mathematics'},
      {'id': '2', 'title': 'Basic Science Concepts', 'subject': 'Science'},
      {'id': '3', 'title': 'English Grammar Guide', 'subject': 'English'},
      {'id': '4', 'title': 'Introduction to Physics', 'subject': 'Science'},
      {'id': '5', 'title': 'World History', 'subject': 'History'},
      {'id': '6', 'title': 'Ghana Geography', 'subject': 'Geography'},
    ];
  }

  List<Map<String, dynamic>> _getAllSearchableTeachers() {
    return [
      {'id': '1', 'name': 'Mr. Kweku Mensah', 'subject': 'Mathematics'},
      {'id': '2', 'name': 'Mrs. Abena Darko', 'subject': 'Science'},
      {'id': '3', 'name': 'Mr. Kofi Asante', 'subject': 'English'},
      {'id': '4', 'name': 'Ms. Akua Boateng', 'subject': 'History'},
    ];
  }

  Widget _buildDemoBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(
        gradient: ModernTheme.warmGradient,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.info_outline, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          const Text(
            'Demo Mode Active',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '•',
            style: TextStyle(color: Colors.white.withAlpha(150)),
          ),
          const SizedBox(width: 12),
          Text(
            _getRoleDisplayName(context),
            style: TextStyle(
              color: Colors.white.withAlpha(220),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final padding = Responsive.responsivePadding(context);

    // Get the current page based on selected index
    final navItems = _getNavItems(context);
    final currentPage = _selectedIndex < navItems.length
        ? navItems[_selectedIndex]['label'] as String
        : 'Dashboard';

    return Container(
      color: const Color(0xFFF8FAFC),
      child: _buildPageContent(currentPage, isMobile, padding),
    );
  }

  Widget _buildPageContent(String page, bool isMobile, EdgeInsets padding) {
    switch (page) {
      case 'Dashboard':
        return _buildDashboardPage(isMobile, padding);
      case 'Attendance':
        return _buildAttendancePage(isMobile, padding);
      case 'Library':
        // Use the new Kindle-style library screen
        return const KindleLibraryScreen();
      case 'Quiz':
      case 'Quizzes':
        // Use the new modern quizzes screen
        return const ModernQuizzesScreen();
      case 'Messages':
        // Use the actual messages screen
        return const MessagesScreen();
      case 'Teachers':
        return _buildTeachersPage(isMobile, padding);
      case 'Students':
      case 'My Children':
        return _buildStudentsPage(context, isMobile, padding);
      case 'Analytics':
      case 'Reports':
        return _buildAnalyticsPage(isMobile, padding);
      case 'Schools':
        return _buildSchoolsPage(isMobile, padding);
      case 'Districts':
        return _buildDistrictsPage(isMobile, padding);
      case 'Users':
        return _buildUsersPage(isMobile, padding);
      case 'Achievements':
        return _buildAchievementsPage(isMobile, padding);
      case 'Competitions':
        return _buildCompetitionsPage(isMobile, padding);
      case 'Schedule':
        return _buildSchedulePage(isMobile, padding);
      case 'Report Card':
        return _buildReportCardPage(isMobile, padding);
      case 'Settings':
        return _buildSettingsPage(isMobile, padding);
      default:
        return _buildDashboardPage(isMobile, padding);
    }
  }

  Widget _buildDashboardPage(bool isMobile, EdgeInsets padding) {
    return SingleChildScrollView(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Stats Cards
          _buildStatsSection(context, isMobile),
          const SizedBox(height: 32),

          // Quick Actions
          _buildQuickActions(context, isMobile),
          const SizedBox(height: 32),

          // Recent Activity & Schedule
          isMobile
              ? Column(
                  children: [
                    _buildRecentActivity(context),
                    const SizedBox(height: 24),
                    _buildScheduleCard(context),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: _buildRecentActivity(context)),
                    const SizedBox(width: 24),
                    Expanded(flex: 2, child: _buildScheduleCard(context)),
                  ],
                ),
        ],
      ),
    );
  }

  // Attendance state
  String? _selectedAttendanceClassId;
  Map<String, String> _attendanceStatus = {}; // studentId -> status

  Widget _buildAttendancePage(bool isMobile, EdgeInsets padding) {
    final role = _getCurrentRole(context);
    final isTeacher = role == 'teacher';
    final isParent = role == 'parent';

    return SingleChildScrollView(
      padding: padding,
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
                  children: _getTeacherAttendanceClasses().map((classItem) {
                    final isSelected =
                        _selectedAttendanceClassId == classItem['id'];
                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: ChoiceChip(
                        label: Text(classItem['name'] as String),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedAttendanceClassId =
                                selected ? classItem['id'] as String : null;
                            _attendanceStatus = {}; // Reset attendance status
                            // Initialize all students as present
                            if (selected) {
                              for (final student
                                  in _getClassStudentsForAttendance(
                                      classItem['id'] as String)) {
                                _attendanceStatus[student['id'] as String] =
                                    'present';
                              }
                            }
                          });
                        },
                        selectedColor: ModernTheme.primaryBlue.withAlpha(30),
                        backgroundColor: Colors.grey.shade100,
                        labelStyle: TextStyle(
                          color: isSelected
                              ? ModernTheme.primaryBlue
                              : context.textSecondary,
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
            if (_selectedAttendanceClassId != null) ...[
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
                            _formatDate(DateTime.now()),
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
                      onPressed: () {
                        setState(() {
                          for (final key in _attendanceStatus.keys) {
                            _attendanceStatus[key] = 'present';
                          }
                        });
                      },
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
                      onPressed: () {
                        setState(() {
                          for (final key in _attendanceStatus.keys) {
                            _attendanceStatus[key] = 'absent';
                          }
                        });
                      },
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
                  children: _getClassStudentsForAttendance(
                          _selectedAttendanceClassId!)
                      .map((student) {
                    return _buildStudentAttendanceRow(student);
                  }).toList(),
                ),
              ),
              const SizedBox(height: 24),

              // Submit button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    _submitAttendance();
                  },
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
              title: 'My Children\'s Attendance',
              child: Column(
                children: _getParentChildren().map((child) {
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

  Widget _buildStudentAttendanceRow(Map<String, dynamic> student) {
    final studentId = student['id'] as String;
    final status = _attendanceStatus[studentId] ?? 'present';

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
            backgroundColor: _getColorFromName(student['name'] as String),
            child: Text(
              _getInitials(student['name'] as String),
              style: TextStyle(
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
    final isSelected = _attendanceStatus[studentId] == statusValue;

    return InkWell(
      onTap: () {
        setState(() {
          _attendanceStatus[studentId] = statusValue;
        });
      },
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
                backgroundColor: _getColorFromName(child['name'] as String),
                child: Text(
                  _getInitials(child['name'] as String),
                  style: TextStyle(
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
                      child['class'] as String,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: ModernTheme.success.withAlpha(20),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  '96% Present',
                  style: TextStyle(
                    color: ModernTheme.success,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildAttendanceMiniStat('Present', '72', ModernTheme.success),
              _buildAttendanceMiniStat('Absent', '2', ModernTheme.error),
              _buildAttendanceMiniStat('Late', '1', ModernTheme.warning),
              _buildAttendanceMiniStat('Excused', '0', ModernTheme.info),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceMiniStat(String label, String value, Color color) {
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
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildAttendanceHistoryItem(
      String date, String className, int present, int absent, int late) {
    final total = present + absent + late;
    final presentPercent = (present / total * 100).round();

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
                    fontSize: 15,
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
            children: [
              _buildSmallChip('$present P', ModernTheme.success),
              const SizedBox(width: 6),
              _buildSmallChip('$absent A', ModernTheme.error),
              const SizedBox(width: 6),
              _buildSmallChip('$late L', ModernTheme.warning),
            ],
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: presentPercent >= 90
                  ? ModernTheme.success.withAlpha(20)
                  : ModernTheme.warning.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$presentPercent%',
              style: TextStyle(
                color: presentPercent >= 90
                    ? ModernTheme.success
                    : ModernTheme.warning,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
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
    final days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ];
    return '${days[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  List<Map<String, dynamic>> _getTeacherAttendanceClasses() {
    // TODO: Fetch from database
    return [
      {'id': 'class1', 'name': 'Class 5A'},
      {'id': 'class2', 'name': 'Class 5B'},
      {'id': 'class3', 'name': 'Class 6A'},
      {'id': 'class4', 'name': 'Class 4A'},
    ];
  }

  List<Map<String, dynamic>> _getClassStudentsForAttendance(String classId) {
    // Trigger loading of class students if needed
    if (_loadedClassId != classId) {
      _loadClassStudents(classId);
    }
    // Return loaded data with rollNo included or fallback for demo mode
    if (_classStudents.isNotEmpty && _loadedClassId == classId) {
      return _classStudents;
    }
    // Fallback data for demo mode
    if (widget.demoMode) {
      return [
        {'id': 'std1', 'name': 'Kwame Asante', 'rollNo': '001'},
        {'id': 'std2', 'name': 'Abena Osei', 'rollNo': '002'},
        {'id': 'std3', 'name': 'Kofi Mensah', 'rollNo': '003'},
        {'id': 'std4', 'name': 'Ama Adjei', 'rollNo': '004'},
        {'id': 'std5', 'name': 'Yaw Boateng', 'rollNo': '005'},
        {'id': 'std6', 'name': 'Akosua Mensah', 'rollNo': '006'},
        {'id': 'std7', 'name': 'Kwesi Ampong', 'rollNo': '007'},
        {'id': 'std8', 'name': 'Efua Darko', 'rollNo': '008'},
        {'id': 'std9', 'name': 'Kofi Agyeman', 'rollNo': '009'},
        {'id': 'std10', 'name': 'Adwoa Sarpong', 'rollNo': '010'},
      ];
    }
    return [];
  }

  void _submitAttendance() {
    // Count attendance
    int present = 0, absent = 0, late = 0, excused = 0;
    for (final status in _attendanceStatus.values) {
      switch (status) {
        case 'present':
          present++;
          break;
        case 'absent':
          absent++;
          break;
        case 'late':
          late++;
          break;
        case 'excused':
          excused++;
          break;
      }
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: ModernTheme.success),
            SizedBox(width: 12),
            Text('Confirm Submission'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('You are about to submit attendance for:'),
            const SizedBox(height: 16),
            _buildSubmitSummaryRow('Present', present, ModernTheme.success),
            _buildSubmitSummaryRow('Absent', absent, ModernTheme.error),
            _buildSubmitSummaryRow('Late', late, ModernTheme.warning),
            _buildSubmitSummaryRow('Excused', excused, ModernTheme.info),
            const SizedBox(height: 8),
            Divider(color: Colors.grey.shade300),
            _buildSubmitSummaryRow('Total', present + absent + late + excused,
                ModernTheme.primaryBlue),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);

              // Save to database
              try {
                final authState = context.read<AuthBloc>().state;
                if (authState is AuthAuthenticated && !widget.demoMode) {
                  await _repository.submitAttendance(
                    classId: _selectedAttendanceClassId!,
                    date: DateTime.now(),
                    attendanceData: _attendanceStatus,
                    markedBy: authState.user.id,
                  );
                }

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Attendance submitted successfully!'),
                      backgroundColor: ModernTheme.success,
                    ),
                  );
                  setState(() {
                    _selectedAttendanceClassId = null;
                    _attendanceStatus = {};
                  });
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to submit: $e'),
                      backgroundColor: ModernTheme.error,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: ModernTheme.success,
            ),
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitSummaryRow(String label, int count, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: color.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              count.toString(),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLibraryPage(bool isMobile, EdgeInsets padding) {
    return SingleChildScrollView(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPageHeader(
              'Digital Library', 'Browse and download educational resources'),
          const SizedBox(height: 24),

          // Search Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(10),
                  blurRadius: 20,
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(Icons.search, color: Colors.grey.shade400),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search books, subjects...',
                      border: InputBorder.none,
                      hintStyle: TextStyle(color: Colors.grey.shade400),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: ModernTheme.primaryBlue.withAlpha(25),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.tune,
                      color: ModernTheme.primaryBlue, size: 20),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Categories
          const Text('Categories',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildCategoryChip(
                  'Mathematics', Icons.calculate, ModernTheme.primaryBlue),
              _buildCategoryChip(
                  'Science', Icons.science, ModernTheme.accentTeal),
              _buildCategoryChip(
                  'English', Icons.menu_book, ModernTheme.primaryPurple),
              _buildCategoryChip(
                  'History', Icons.history_edu, ModernTheme.warning),
              _buildCategoryChip(
                  'Geography', Icons.public, ModernTheme.success),
            ],
          ),
          const SizedBox(height: 32),

          // Available Offline
          _buildSectionCard(
            title: 'Available Offline',
            trailing: TextButton(
                onPressed: () => setState(() => _selectedIndex = 3),
                child: const Text('View All')),
            child: Column(
              children: [
                _buildBookItem(
                    'Introduction to Algebra', 'Grade 5-6', '2.4 MB', true),
                _buildBookItem(
                    'Basic Science Concepts', 'Grade 4-5', '3.1 MB', true),
                _buildBookItem(
                    'English Grammar Guide', 'All Grades', '1.8 MB', false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizPage(bool isMobile, EdgeInsets padding) {
    return SingleChildScrollView(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPageHeader('Quizzes & Competitions',
              'Create quizzes and join inter-school competitions'),
          const SizedBox(height: 24),

          // Active Quizzes
          _buildSectionCard(
            title: 'Active Quizzes',
            child: Column(
              children: [
                _buildQuizItem('Mathematics Weekly Quiz', 'Due: Feb 5, 2026',
                    45, ModernTheme.primaryBlue),
                _buildQuizItem('Science Chapter Test', 'Due: Feb 7, 2026', 30,
                    ModernTheme.accentTeal),
                _buildQuizItem('English Vocabulary', 'Due: Feb 10, 2026', 20,
                    ModernTheme.primaryPurple),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Upcoming Competitions
          _buildSectionCard(
            title: 'Upcoming Competitions',
            child: Column(
              children: [
                _buildCompetitionItem(
                    'District Math Olympiad', 'Feb 15, 2026', '12 schools'),
                _buildCompetitionItem(
                    'Regional Science Fair', 'Mar 1, 2026', '8 schools'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesPage(bool isMobile, EdgeInsets padding) {
    return SingleChildScrollView(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPageHeader('Messages', 'Communicate with parents and teachers'),
          const SizedBox(height: 24),

          // Message Stats
          Row(
            children: [
              Expanded(
                  child:
                      _buildMiniStat('Inbox', '12', ModernTheme.primaryBlue)),
              const SizedBox(width: 16),
              Expanded(child: _buildMiniStat('Unread', '3', ModernTheme.error)),
              const SizedBox(width: 16),
              Expanded(
                  child: _buildMiniStat('Sent', '24', ModernTheme.success)),
            ],
          ),
          const SizedBox(height: 24),

          // Recent Messages
          _buildSectionCard(
            title: 'Recent Messages',
            child: Column(
              children: [
                _buildMessageItem('Mrs. Addo (Parent)',
                    'Regarding Kofi\'s absence...', '2h ago', true),
                _buildMessageItem('Mr. Mensah (Principal)',
                    'Staff meeting reminder', '5h ago', false),
                _buildMessageItem('Ms. Owusu (Parent)',
                    'Thank you for the feedback', '1d ago', false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeachersPage(bool isMobile, EdgeInsets padding) {
    return SingleChildScrollView(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPageHeader('Teachers', 'Manage teaching staff'),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                  child: _buildMiniStat(
                      'Total Teachers', '48', ModernTheme.primaryBlue)),
              const SizedBox(width: 16),
              Expanded(
                  child: _buildMiniStat('Active', '45', ModernTheme.success)),
              const SizedBox(width: 16),
              Expanded(
                  child: _buildMiniStat('On Leave', '3', ModernTheme.warning)),
            ],
          ),
          const SizedBox(height: 24),
          _buildSectionCard(
            title: 'Teacher List',
            trailing: TextButton.icon(
              onPressed: () => _showAddTeacherDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Teacher'),
            ),
            child: Column(
              children: [
                _buildTeacherItem(
                    'Mr. Kwame Asante', 'Mathematics', 'Class 5A, 5B, 6A'),
                _buildTeacherItem(
                    'Mrs. Ama Serwaa', 'Science', 'Class 4A, 4B, 5A'),
                _buildTeacherItem(
                    'Mr. Yaw Boateng', 'English', 'Class 3A, 3B, 4A'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentsPage(
      BuildContext context, bool isMobile, EdgeInsets padding) {
    final role = _getCurrentRole(context);
    return SingleChildScrollView(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPageHeader(
            role == 'parent' ? 'My Children' : 'Students',
            role == 'parent'
                ? 'Track your children\'s progress'
                : 'Manage student records',
          ),
          const SizedBox(height: 24),
          if (role == 'parent') ...[
            _buildChildCard('Kofi Mensah', 'Class 5A', 96, 'A'),
            const SizedBox(height: 16),
            _buildChildCard('Ama Mensah', 'Class 3B', 92, 'A-'),
          ] else ...[
            Row(
              children: [
                Expanded(
                    child: _buildMiniStat(
                        'Total Students', '1,247', ModernTheme.primaryBlue)),
                const SizedBox(width: 16),
                Expanded(
                    child:
                        _buildMiniStat('Boys', '648', ModernTheme.accentTeal)),
                const SizedBox(width: 16),
                Expanded(
                    child: _buildMiniStat(
                        'Girls', '599', ModernTheme.primaryPurple)),
              ],
            ),
            const SizedBox(height: 24),
            _buildSectionCard(
              title: 'Student List',
              child: Column(
                children: [
                  _buildStudentItem('Kofi Mensah', 'Class 5A', 'STU001'),
                  _buildStudentItem('Ama Owusu', 'Class 5A', 'STU002'),
                  _buildStudentItem('Kwame Asante', 'Class 5B', 'STU003'),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAnalyticsPage(bool isMobile, EdgeInsets padding) {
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
              onPressed: () => _showGenerateReportDialog(context),
              child: const Text('Generate New'),
            ),
            child: Column(
              children: [
                _buildReportItem('Term 1 Attendance Report',
                    'Generated Dec 15, 2025', Icons.fact_check),
                _buildReportItem('Academic Performance Q3',
                    'Generated Nov 30, 2025', Icons.trending_up),
                _buildReportItem('Library Usage Statistics',
                    'Generated Nov 20, 2025', Icons.menu_book),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceChart() {
    // Simple bar chart visualization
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
                  color: context.textSecondary,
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
        // Visual bar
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
                            style: TextStyle(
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
        // Legend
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
                  style: TextStyle(fontSize: 12, color: context.textSecondary),
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildReportItem(String title, String date, IconData icon) {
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

  Widget _buildSchoolsPage(bool isMobile, EdgeInsets padding) {
    return SingleChildScrollView(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPageHeader('Schools', 'Manage schools in your district'),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                  child: _buildMiniStat(
                      'Total Schools', '127', ModernTheme.primaryBlue)),
              const SizedBox(width: 16),
              Expanded(
                  child:
                      _buildMiniStat('Primary', '89', ModernTheme.accentTeal)),
              const SizedBox(width: 16),
              Expanded(
                  child:
                      _buildMiniStat('JHS', '38', ModernTheme.primaryPurple)),
            ],
          ),
          const SizedBox(height: 24),
          _buildSectionCard(
            title: 'School List',
            child: Column(
              children: [
                _buildSchoolItem(
                    'Accra Academy', 'Accra Metropolitan', '1,247 students'),
                _buildSchoolItem(
                    'Wesley Girls High', 'Cape Coast', '980 students'),
                _buildSchoolItem(
                    'Mfantsipim School', 'Cape Coast', '1,102 students'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDistrictsPage(bool isMobile, EdgeInsets padding) {
    return SingleChildScrollView(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPageHeader('Districts', 'Manage district education offices'),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                  child: _buildMiniStat(
                      'Total Districts', '16', ModernTheme.primaryBlue)),
              const SizedBox(width: 16),
              Expanded(
                  child: _buildMiniStat(
                      'Schools', '2,450', ModernTheme.accentTeal)),
              const SizedBox(width: 16),
              Expanded(
                  child: _buildMiniStat(
                      'Students', '125K', ModernTheme.primaryPurple)),
            ],
          ),
          const SizedBox(height: 24),
          _buildSectionCard(
            title: 'District List',
            child: Column(
              children: [
                _buildDistrictItem(
                    'Greater Accra', '450 schools', '52,000 students'),
                _buildDistrictItem('Ashanti', '380 schools', '45,000 students'),
                _buildDistrictItem('Central', '320 schools', '38,000 students'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsersPage(bool isMobile, EdgeInsets padding) {
    return SingleChildScrollView(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPageHeader(
              'User Management', 'Manage system users and permissions'),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                  child: _buildMiniStat(
                      'Total Users', '5,432', ModernTheme.primaryBlue)),
              const SizedBox(width: 16),
              Expanded(
                  child: _buildMiniStat(
                      'Teachers', '1,200', ModernTheme.accentTeal)),
              const SizedBox(width: 16),
              Expanded(
                  child: _buildMiniStat(
                      'Parents', '3,500', ModernTheme.primaryPurple)),
            ],
          ),
          const SizedBox(height: 24),
          _buildSectionCard(
            title: 'Recent Users',
            child: Column(
              children: [
                _buildUserItem(
                    'Mr. Kwame Asante', 'Teacher', 'kwame@school.edu.gh'),
                _buildUserItem('Mrs. Ama Mensah', 'Parent', 'ama@gmail.com'),
                _buildUserItem('Admin User', 'Super Admin', 'admin@edulink.gh'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementsPage(bool isMobile, EdgeInsets padding) {
    return SingleChildScrollView(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPageHeader('Achievements', 'Your badges and accomplishments'),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                  child: _buildMiniStat(
                      'Total Badges', '12', ModernTheme.primaryBlue)),
              const SizedBox(width: 16),
              Expanded(
                  child:
                      _buildMiniStat('Points', '2,450', ModernTheme.warning)),
              const SizedBox(width: 16),
              Expanded(
                  child: _buildMiniStat('Rank', '#15', ModernTheme.success)),
            ],
          ),
          const SizedBox(height: 24),
          _buildSectionCard(
            title: 'Recent Achievements',
            child: Column(
              children: [
                _buildAchievementItem(
                    '🏆', 'Quiz Champion', 'Won 5 quizzes in a row'),
                _buildAchievementItem(
                    '📚', 'Bookworm', 'Read 10 library books'),
                _buildAchievementItem(
                    '⭐', 'Perfect Attendance', '30 days streak'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSchedulePage(bool isMobile, EdgeInsets padding) {
    // Days of the week
    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
    final selectedDay = DateTime.now().weekday <= 5
        ? days[DateTime.now().weekday - 1]
        : days[0];

    // Sample timetable data - in production, this would come from the database
    final timetable = {
      'Monday': [
        {
          'time': '08:00 - 08:45',
          'subject': 'Mathematics',
          'teacher': 'Mr. Asante',
          'room': 'Room 101'
        },
        {
          'time': '08:45 - 09:30',
          'subject': 'English Language',
          'teacher': 'Mrs. Serwaa',
          'room': 'Room 101'
        },
        {
          'time': '09:30 - 10:00',
          'subject': 'Break',
          'teacher': '',
          'room': ''
        },
        {
          'time': '10:00 - 10:45',
          'subject': 'Science',
          'teacher': 'Mr. Boateng',
          'room': 'Lab 1'
        },
        {
          'time': '10:45 - 11:30',
          'subject': 'Social Studies',
          'teacher': 'Mrs. Adjei',
          'room': 'Room 101'
        },
        {
          'time': '11:30 - 12:15',
          'subject': 'ICT',
          'teacher': 'Mr. Mensah',
          'room': 'Computer Lab'
        },
        {
          'time': '12:15 - 13:00',
          'subject': 'Lunch Break',
          'teacher': '',
          'room': ''
        },
        {
          'time': '13:00 - 13:45',
          'subject': 'Creative Arts',
          'teacher': 'Mrs. Owusu',
          'room': 'Art Room'
        },
        {
          'time': '13:45 - 14:30',
          'subject': 'Physical Education',
          'teacher': 'Mr. Tetteh',
          'room': 'Field'
        },
      ],
      'Tuesday': [
        {
          'time': '08:00 - 08:45',
          'subject': 'English Language',
          'teacher': 'Mrs. Serwaa',
          'room': 'Room 101'
        },
        {
          'time': '08:45 - 09:30',
          'subject': 'Mathematics',
          'teacher': 'Mr. Asante',
          'room': 'Room 101'
        },
        {
          'time': '09:30 - 10:00',
          'subject': 'Break',
          'teacher': '',
          'room': ''
        },
        {
          'time': '10:00 - 10:45',
          'subject': 'French',
          'teacher': 'Mrs. Diallo',
          'room': 'Room 102'
        },
        {
          'time': '10:45 - 11:30',
          'subject': 'Science',
          'teacher': 'Mr. Boateng',
          'room': 'Lab 1'
        },
        {
          'time': '11:30 - 12:15',
          'subject': 'Akan',
          'teacher': 'Mr. Osei',
          'room': 'Room 101'
        },
        {
          'time': '12:15 - 13:00',
          'subject': 'Lunch Break',
          'teacher': '',
          'room': ''
        },
        {
          'time': '13:00 - 13:45',
          'subject': 'Social Studies',
          'teacher': 'Mrs. Adjei',
          'room': 'Room 101'
        },
        {
          'time': '13:45 - 14:30',
          'subject': 'Religious & Moral Ed.',
          'teacher': 'Mr. Amoah',
          'room': 'Room 103'
        },
      ],
      'Wednesday': [
        {
          'time': '08:00 - 08:45',
          'subject': 'Science',
          'teacher': 'Mr. Boateng',
          'room': 'Lab 1'
        },
        {
          'time': '08:45 - 09:30',
          'subject': 'Mathematics',
          'teacher': 'Mr. Asante',
          'room': 'Room 101'
        },
        {
          'time': '09:30 - 10:00',
          'subject': 'Break',
          'teacher': '',
          'room': ''
        },
        {
          'time': '10:00 - 10:45',
          'subject': 'English Language',
          'teacher': 'Mrs. Serwaa',
          'room': 'Room 101'
        },
        {
          'time': '10:45 - 11:30',
          'subject': 'ICT',
          'teacher': 'Mr. Mensah',
          'room': 'Computer Lab'
        },
        {
          'time': '11:30 - 12:15',
          'subject': 'French',
          'teacher': 'Mrs. Diallo',
          'room': 'Room 102'
        },
        {
          'time': '12:15 - 13:00',
          'subject': 'Lunch Break',
          'teacher': '',
          'room': ''
        },
        {
          'time': '13:00 - 13:45',
          'subject': 'Mathematics',
          'teacher': 'Mr. Asante',
          'room': 'Room 101'
        },
        {
          'time': '13:45 - 14:30',
          'subject': 'Library Period',
          'teacher': 'Mrs. Kyei',
          'room': 'Library'
        },
      ],
      'Thursday': [
        {
          'time': '08:00 - 08:45',
          'subject': 'Social Studies',
          'teacher': 'Mrs. Adjei',
          'room': 'Room 101'
        },
        {
          'time': '08:45 - 09:30',
          'subject': 'English Language',
          'teacher': 'Mrs. Serwaa',
          'room': 'Room 101'
        },
        {
          'time': '09:30 - 10:00',
          'subject': 'Break',
          'teacher': '',
          'room': ''
        },
        {
          'time': '10:00 - 10:45',
          'subject': 'Mathematics',
          'teacher': 'Mr. Asante',
          'room': 'Room 101'
        },
        {
          'time': '10:45 - 11:30',
          'subject': 'Science',
          'teacher': 'Mr. Boateng',
          'room': 'Lab 1'
        },
        {
          'time': '11:30 - 12:15',
          'subject': 'Akan',
          'teacher': 'Mr. Osei',
          'room': 'Room 101'
        },
        {
          'time': '12:15 - 13:00',
          'subject': 'Lunch Break',
          'teacher': '',
          'room': ''
        },
        {
          'time': '13:00 - 13:45',
          'subject': 'Physical Education',
          'teacher': 'Mr. Tetteh',
          'room': 'Field'
        },
        {
          'time': '13:45 - 14:30',
          'subject': 'Creative Arts',
          'teacher': 'Mrs. Owusu',
          'room': 'Art Room'
        },
      ],
      'Friday': [
        {
          'time': '08:00 - 08:45',
          'subject': 'Mathematics',
          'teacher': 'Mr. Asante',
          'room': 'Room 101'
        },
        {
          'time': '08:45 - 09:30',
          'subject': 'Science',
          'teacher': 'Mr. Boateng',
          'room': 'Lab 1'
        },
        {
          'time': '09:30 - 10:00',
          'subject': 'Break',
          'teacher': '',
          'room': ''
        },
        {
          'time': '10:00 - 10:45',
          'subject': 'English Language',
          'teacher': 'Mrs. Serwaa',
          'room': 'Room 101'
        },
        {
          'time': '10:45 - 11:30',
          'subject': 'ICT',
          'teacher': 'Mr. Mensah',
          'room': 'Computer Lab'
        },
        {
          'time': '11:30 - 12:15',
          'subject': 'Religious & Moral Ed.',
          'teacher': 'Mr. Amoah',
          'room': 'Room 103'
        },
        {
          'time': '12:15 - 13:00',
          'subject': 'Lunch Break',
          'teacher': '',
          'room': ''
        },
        {
          'time': '13:00 - 14:30',
          'subject': 'Club Activities',
          'teacher': 'Various',
          'room': 'Various'
        },
      ],
    };

    return StatefulBuilder(
      builder: (context, setStateLocal) {
        String currentDay = selectedDay;

        return SingleChildScrollView(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPageHeader('Class Schedule', 'Your weekly timetable'),
              const SizedBox(height: 24),

              // Current Class Info Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: ModernTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(50),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.class_rounded,
                          color: Colors.white, size: 32),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Class 5A',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Basic School • 2025/2026 Academic Year',
                            style: TextStyle(
                              color: Colors.white.withAlpha(200),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Day Selector
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: days.map((day) {
                    final isSelected = currentDay == day;
                    final isToday = DateTime.now().weekday <= 5 &&
                        days[DateTime.now().weekday - 1] == day;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(day.substring(0, 3)),
                            if (isToday) ...[
                              const SizedBox(width: 4),
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: ModernTheme.success,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ],
                        ),
                        selected: isSelected,
                        onSelected: (_) {
                          setStateLocal(() => currentDay = day);
                        },
                        selectedColor: ModernTheme.primaryBlue,
                        labelStyle: TextStyle(
                          color:
                              isSelected ? Colors.white : context.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: isSelected
                                ? ModernTheme.primaryBlue
                                : Colors.grey.shade300,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 24),

              // Timetable
              _buildSectionCard(
                title: currentDay,
                child: Column(
                  children: (timetable[currentDay] ?? []).map((period) {
                    final isBreak = period['subject'] == 'Break' ||
                        period['subject'] == 'Lunch Break';
                    return _buildPeriodItem(
                      time: period['time'] as String,
                      subject: period['subject'] as String,
                      teacher: period['teacher'] as String,
                      room: period['room'] as String,
                      isBreak: isBreak,
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 24),

              // Enrolled Courses
              _buildSectionCard(
                title: 'Enrolled Courses',
                trailing: TextButton.icon(
                  onPressed: () => _showCourseEnrollmentDialog(),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Enroll'),
                ),
                child: Column(
                  children: [
                    _buildCourseItem('Mathematics', 'Mr. Asante',
                        'Core Subject', ModernTheme.primaryBlue),
                    _buildCourseItem('English Language', 'Mrs. Serwaa',
                        'Core Subject', ModernTheme.success),
                    _buildCourseItem('Science', 'Mr. Boateng', 'Core Subject',
                        ModernTheme.accentTeal),
                    _buildCourseItem('French', 'Mrs. Diallo', 'Elective',
                        ModernTheme.primaryPurple),
                    _buildCourseItem(
                        'ICT', 'Mr. Mensah', 'Elective', ModernTheme.warning),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPeriodItem({
    required String time,
    required String subject,
    required String teacher,
    required String room,
    bool isBreak = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isBreak ? Colors.grey.shade100 : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isBreak
              ? Colors.grey.shade200
              : ModernTheme.primaryBlue.withAlpha(50),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 80,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            decoration: BoxDecoration(
              color: isBreak
                  ? Colors.grey.shade200
                  : ModernTheme.primaryBlue.withAlpha(25),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              time.split(' - ')[0],
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: isBreak ? Colors.grey.shade600 : ModernTheme.primaryBlue,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: isBreak ? Colors.grey.shade500 : context.textPrimary,
                  ),
                ),
                if (!isBreak && teacher.isNotEmpty)
                  Text(
                    '$teacher • $room',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
              ],
            ),
          ),
          if (!isBreak)
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _getSubjectColor(subject).withAlpha(25),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _getSubjectIcon(subject),
                color: _getSubjectColor(subject),
                size: 18,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCourseItem(
      String name, String teacher, String type, Color color) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withAlpha(25),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(_getSubjectIcon(name), color: color, size: 20),
      ),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('$teacher • $type'),
      trailing: PopupMenuButton(
        icon: const Icon(Icons.more_vert, size: 20),
        itemBuilder: (context) => [
          const PopupMenuItem(value: 'view', child: Text('View Course')),
          const PopupMenuItem(
              value: 'materials', child: Text('Course Materials')),
          const PopupMenuItem(value: 'unenroll', child: Text('Unenroll')),
        ],
        onSelected: (value) {
          if (value == 'unenroll') {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Unenrolled from $name')),
            );
          }
        },
      ),
    );
  }

  Color _getSubjectColor(String subject) {
    switch (subject.toLowerCase()) {
      case 'mathematics':
        return ModernTheme.primaryBlue;
      case 'english language':
      case 'english':
        return ModernTheme.success;
      case 'science':
        return ModernTheme.accentTeal;
      case 'social studies':
        return ModernTheme.warning;
      case 'ict':
        return ModernTheme.primaryPurple;
      case 'french':
        return ModernTheme.error;
      case 'akan':
        return ModernTheme.warning;
      default:
        return Colors.grey;
    }
  }

  IconData _getSubjectIcon(String subject) {
    switch (subject.toLowerCase()) {
      case 'mathematics':
        return Icons.calculate;
      case 'english language':
      case 'english':
        return Icons.menu_book;
      case 'science':
        return Icons.science;
      case 'social studies':
        return Icons.public;
      case 'ict':
        return Icons.computer;
      case 'french':
      case 'akan':
        return Icons.language;
      case 'physical education':
        return Icons.sports_soccer;
      case 'creative arts':
        return Icons.palette;
      case 'library period':
        return Icons.local_library;
      default:
        return Icons.book;
    }
  }

  void _showCourseEnrollmentDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Enroll in Course'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Select a course to enroll:',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              _buildEnrollmentOption(
                  'Physical Education', 'Mr. Tetteh', 'Elective'),
              _buildEnrollmentOption('Music', 'Mrs. Asare', 'Elective'),
              _buildEnrollmentOption(
                  'Home Economics', 'Mrs. Boadu', 'Elective'),
              _buildEnrollmentOption(
                  'Technical Skills', 'Mr. Danso', 'Elective'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildEnrollmentOption(String course, String teacher, String type) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: ModernTheme.primaryBlue.withAlpha(25),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(_getSubjectIcon(course),
            color: ModernTheme.primaryBlue, size: 20),
      ),
      title: Text(course),
      subtitle: Text('$teacher • $type'),
      trailing: ElevatedButton(
        onPressed: () {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Enrolled in $course!'),
              backgroundColor: ModernTheme.success,
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: ModernTheme.primaryBlue,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        child: const Text('Enroll'),
      ),
    );
  }

  Widget _buildCompetitionsPage(bool isMobile, EdgeInsets padding) {
    return SingleChildScrollView(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPageHeader(
              'Competitions', 'Inter-school academic competitions'),
          const SizedBox(height: 24),
          _buildSectionCard(
            title: 'Upcoming Competitions',
            child: Column(
              children: [
                _buildCompetitionItem(
                    'District Math Olympiad', 'Feb 15, 2026', '12 schools'),
                _buildCompetitionItem(
                    'Regional Science Fair', 'Mar 1, 2026', '8 schools'),
                _buildCompetitionItem(
                    'National Spelling Bee', 'Apr 10, 2026', '50 schools'),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionCard(
            title: 'Past Results',
            child: Column(
              children: [
                _buildResultItem(
                    'English Quiz 2025', '2nd Place', ModernTheme.success),
                _buildResultItem(
                    'Math Competition 2025', '1st Place', ModernTheme.warning),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Track selected child for report card (parent)
  String? _selectedChildId;
  // Track selected class and student for report card (teacher)
  String? _selectedClassId;
  String? _selectedStudentId;

  Widget _buildReportCardPage(bool isMobile, EdgeInsets padding) {
    final role = _getCurrentRole(context);
    final isTeacher = role == 'teacher';
    final isParent = role == 'parent';

    return SingleChildScrollView(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPageHeader(
            'Report Card',
            isParent
                ? 'View your children\'s academic progress'
                : 'Manage student grades and comments',
          ),
          const SizedBox(height: 24),

          // Teacher: Class and Student selector
          if (isTeacher) ...[
            _buildSectionCard(
              title: 'Select Class',
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _getTeacherClasses().map((classItem) {
                    final isSelected = _selectedClassId == classItem['id'];
                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: ChoiceChip(
                        label: Text(classItem['name'] as String),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedClassId =
                                selected ? classItem['id'] as String : null;
                            _selectedStudentId = null;
                          });
                        },
                        selectedColor: ModernTheme.primaryBlue.withAlpha(30),
                        backgroundColor: Colors.grey.shade100,
                        labelStyle: TextStyle(
                          color: isSelected
                              ? ModernTheme.primaryBlue
                              : context.textSecondary,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_selectedClassId != null) ...[
              _buildSectionCard(
                title: 'Select Student',
                child: Column(
                  children: _getClassStudents(_selectedClassId!).map((student) {
                    final isSelected = _selectedStudentId == student['id'];
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedStudentId = student['id'] as String;
                        });
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? ModernTheme.primaryBlue.withAlpha(20)
                              : Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? ModernTheme.primaryBlue
                                : Colors.grey.shade200,
                          ),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor:
                                  _getColorFromName(student['name'] as String),
                              child: Text(
                                _getInitials(student['name'] as String),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                student['name'] as String,
                                style: TextStyle(
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                            if (isSelected)
                              const Icon(
                                Icons.check_circle,
                                color: ModernTheme.primaryBlue,
                                size: 20,
                              ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ],

          // Parent: Child selector
          if (isParent) ...[
            _buildSectionCard(
              title: 'Select Child',
              child: Column(
                children: _getParentChildren().map((child) {
                  final isSelected = _selectedChildId == child['id'];
                  return InkWell(
                    onTap: () {
                      setState(() {
                        _selectedChildId = child['id'] as String;
                      });
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? ModernTheme.primaryBlue.withAlpha(20)
                            : Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? ModernTheme.primaryBlue
                              : Colors.grey.shade200,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor:
                                _getColorFromName(child['name'] as String),
                            child: Text(
                              _getInitials(child['name'] as String),
                              style: TextStyle(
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
                                  '${child['class']} • ${child['school']}',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            const Icon(
                              Icons.check_circle,
                              color: ModernTheme.primaryBlue,
                            ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),
          ],

          // Report Card Content - Show when student is selected
          if ((isParent && _selectedChildId != null) ||
              (isTeacher && _selectedStudentId != null) ||
              (!isParent && !isTeacher)) ...[
            // Term Selector
            _buildSectionCard(
              title: 'Academic Period',
              child: Row(
                children: [
                  _buildTermChip('Term 1', true),
                  const SizedBox(width: 8),
                  _buildTermChip('Term 2', false),
                  const SizedBox(width: 8),
                  _buildTermChip('Term 3', false),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Overall Performance
            _buildSectionCard(
              title: 'Overall Performance',
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildPerformanceMetric(
                          'Average', '82%', ModernTheme.primaryBlue),
                      _buildPerformanceMetric(
                          'Position', '5th', ModernTheme.accentTeal),
                      _buildPerformanceMetric(
                          'Attendance', '96%', ModernTheme.success),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Class Teacher\'s Comment',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'An excellent student who shows great enthusiasm for learning. '
                              'Continues to improve in all subjects. Keep up the good work!',
                              style: TextStyle(
                                color: context.textSecondary,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Grades by Subject
            _buildSectionCard(
              title: 'Subject Grades',
              child: Column(
                children: _getSubjectGrades().map((subject) {
                  return _buildGradeItem(subject);
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),

            // Behavior & Conduct
            _buildSectionCard(
              title: 'Behavior & Conduct',
              child: Column(
                children: [
                  _buildBehaviorItem('Punctuality', 'Excellent',
                      Icons.access_time, ModernTheme.success),
                  _buildBehaviorItem('Class Participation', 'Very Good',
                      Icons.record_voice_over, ModernTheme.primaryBlue),
                  _buildBehaviorItem('Homework', 'Good', Icons.assignment,
                      ModernTheme.accentTeal),
                  _buildBehaviorItem('Conduct', 'Excellent',
                      Icons.sentiment_satisfied, ModernTheme.success),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Download/Print Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Generating PDF report...')),
                  );
                },
                icon: const Icon(Icons.download),
                label: const Text('Download Report Card'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            // Teacher: Edit Grades Button
            if (isTeacher) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _showEditGradesDialog(),
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit Grades'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ] else ...[
            // Prompt to select student/child
            Container(
              padding: const EdgeInsets.all(48),
              alignment: Alignment.center,
              child: Column(
                children: [
                  Icon(
                    Icons.person_search_rounded,
                    size: 80,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isParent
                        ? 'Select a child to view their report card'
                        : isTeacher
                            ? 'Select a class and student to manage their report card'
                            : 'Select a student to view their report card',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showEditGradesDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Edit Student Grades',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  children: _getSubjectGrades().map((subject) {
                    return _buildEditableGradeItem(subject);
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Grades saved successfully'),
                        backgroundColor: ModernTheme.success,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Save Changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEditableGradeItem(Map<String, dynamic> subject) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(subject['icon'] as IconData,
                  color: subject['color'] as Color),
              const SizedBox(width: 12),
              Text(
                subject['name'] as String,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: subject['score'].toString(),
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Score (%)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: subject['grade'] as String,
                  decoration: InputDecoration(
                    labelText: 'Grade',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: ['A+', 'A', 'B+', 'B', 'C+', 'C', 'D', 'E', 'F']
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (value) {},
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            initialValue: subject['comment'] as String? ?? '',
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'Teacher\'s Comment',
              hintText: 'Add a comment for this subject...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTermChip(String term, bool isSelected) {
    return FilterChip(
      label: Text(term),
      selected: isSelected,
      onSelected: (selected) {
        // Handle term selection
      },
      backgroundColor: Colors.grey.shade100,
      selectedColor: ModernTheme.primaryBlue.withAlpha(30),
      checkmarkColor: ModernTheme.primaryBlue,
      labelStyle: TextStyle(
        color: isSelected ? ModernTheme.primaryBlue : context.textSecondary,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  Widget _buildPerformanceMetric(String label, String value, Color color) {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: color.withAlpha(20),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildGradeItem(Map<String, dynamic> subject) {
    final grade = subject['grade'] as String;
    final color = _getGradeColor(grade);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: (subject['color'] as Color).withAlpha(20),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              subject['icon'] as IconData,
              color: subject['color'] as Color,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject['name'] as String,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                if (subject['comment'] != null)
                  Text(
                    subject['comment'] as String,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 13,
                    ),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withAlpha(20),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  grade,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${subject['score']}%',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBehaviorItem(
      String label, String rating, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 15),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color.withAlpha(20),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              rating,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getGradeColor(String grade) {
    switch (grade.toUpperCase()) {
      case 'A':
      case 'A+':
        return ModernTheme.success;
      case 'B':
      case 'B+':
        return ModernTheme.primaryBlue;
      case 'C':
      case 'C+':
        return ModernTheme.accentTeal;
      case 'D':
        return ModernTheme.warning;
      default:
        return ModernTheme.error;
    }
  }

  List<Map<String, dynamic>> _getParentChildren() {
    // Return loaded data from database or fallback for demo mode
    if (_parentChildren.isNotEmpty) {
      return _parentChildren;
    }
    // Fallback data for demo mode
    if (widget.demoMode) {
      return [
        {
          'id': 'child1',
          'name': 'Kofi Mensah',
          'class': 'Class 5A',
          'school': 'Accra Academy Primary',
        },
        {
          'id': 'child2',
          'name': 'Ama Mensah',
          'class': 'Class 3B',
          'school': 'Accra Academy Primary',
        },
      ];
    }
    return [];
  }

  List<Map<String, dynamic>> _getTeacherClasses() {
    // Return loaded data from database or fallback for demo mode
    if (_teacherClasses.isNotEmpty) {
      return _teacherClasses;
    }
    // Fallback data for demo mode
    if (widget.demoMode) {
      return [
        {'id': 'class1', 'name': 'Class 5A - Mathematics'},
        {'id': 'class2', 'name': 'Class 5B - Mathematics'},
        {'id': 'class3', 'name': 'Class 6A - Mathematics'},
        {'id': 'class4', 'name': 'Class 4A - Science'},
      ];
    }
    return [];
  }

  List<Map<String, dynamic>> _getClassStudents(String classId) {
    // Trigger loading of class students if needed
    if (_loadedClassId != classId) {
      _loadClassStudents(classId);
    }
    // Return loaded data or fallback for demo mode
    if (_classStudents.isNotEmpty && _loadedClassId == classId) {
      return _classStudents;
    }
    // Fallback data for demo mode
    if (widget.demoMode) {
      return [
        {'id': 'std1', 'name': 'Kwame Asante'},
        {'id': 'std2', 'name': 'Abena Osei'},
        {'id': 'std3', 'name': 'Kofi Mensah'},
        {'id': 'std4', 'name': 'Ama Adjei'},
        {'id': 'std5', 'name': 'Yaw Boateng'},
        {'id': 'std6', 'name': 'Akosua Mensah'},
        {'id': 'std7', 'name': 'Kwesi Ampong'},
        {'id': 'std8', 'name': 'Efua Darko'},
      ];
    }
    return [];
  }

  List<Map<String, dynamic>> _getSubjectGrades() {
    // TODO: Fetch from database
    return [
      {
        'name': 'Mathematics',
        'grade': 'A',
        'score': 92,
        'icon': Icons.calculate,
        'color': ModernTheme.primaryBlue,
        'comment': 'Excellent problem-solving skills',
      },
      {
        'name': 'English Language',
        'grade': 'B+',
        'score': 85,
        'icon': Icons.book,
        'color': ModernTheme.accentTeal,
        'comment': 'Good writing and comprehension',
      },
      {
        'name': 'Science',
        'grade': 'A',
        'score': 90,
        'icon': Icons.science,
        'color': ModernTheme.success,
        'comment': 'Shows great interest in experiments',
      },
      {
        'name': 'Social Studies',
        'grade': 'B',
        'score': 78,
        'icon': Icons.public,
        'color': ModernTheme.primaryPurple,
        'comment': 'Needs to participate more in discussions',
      },
      {
        'name': 'Creative Arts',
        'grade': 'A+',
        'score': 95,
        'icon': Icons.palette,
        'color': Colors.pink,
        'comment': 'Outstanding creativity',
      },
      {
        'name': 'Physical Education',
        'grade': 'A',
        'score': 88,
        'icon': Icons.sports_soccer,
        'color': Colors.orange,
        'comment': null,
      },
    ];
  }

  Color _getColorFromName(String name) {
    final colors = [
      ModernTheme.primaryBlue,
      ModernTheme.primaryPurple,
      ModernTheme.accentTeal,
      ModernTheme.accentCyan,
      Colors.pink,
      Colors.orange,
    ];
    return colors[name.length % colors.length];
  }

  String _getInitials(String name) {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
      return parts[0][0].toUpperCase();
    }
    return 'U';
  }

  Widget _buildSettingsPage(bool isMobile, EdgeInsets padding) {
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
                _buildSettingsItemWithAction(
                  Icons.person_outline,
                  'Profile',
                  'Edit your profile information',
                  () => Navigator.pushNamed(context, '/profile'),
                ),
                _buildSettingsItemWithAction(
                  Icons.lock_outline,
                  'Password',
                  'Change your password',
                  () => _showChangePasswordDialog(),
                ),
                _buildSettingsItemWithAction(
                  Icons.notifications_outlined,
                  'Notifications',
                  'Manage notification preferences',
                  () => _showNotificationSettings(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          _buildSectionCard(
            title: 'App Settings',
            child: Column(
              children: [
                BlocBuilder<LanguageCubit, LanguageState>(
                  builder: (context, languageState) {
                    return _buildSettingsItemWithAction(
                      Icons.language,
                      'Language',
                      context.read<LanguageCubit>().currentLanguageDisplayName,
                      () => _showLanguageSelector(),
                    );
                  },
                ),
                BlocBuilder<ThemeCubit, ThemeState>(
                  builder: (context, themeState) {
                    return _buildSettingsItemWithAction(
                      Icons.dark_mode_outlined,
                      'Theme',
                      themeState.themeMode == AppThemeMode.light
                          ? 'Light'
                          : themeState.themeMode == AppThemeMode.dark
                              ? 'Dark'
                              : 'System Default',
                      () => _showThemeSelector(),
                    );
                  },
                ),
                _buildSettingsItemWithAction(
                  Icons.download_outlined,
                  'Offline Data',
                  'Manage downloaded content',
                  () => _showOfflineDataManager(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          _buildSectionCard(
            title: 'Support',
            child: Column(
              children: [
                _buildSettingsItemWithAction(
                  Icons.help_outline,
                  'Help Center',
                  'Get help and FAQs',
                  () => _showHelpCenter(),
                ),
                _buildSettingsItemWithAction(
                  Icons.info_outline,
                  'About',
                  'App version 1.0.0',
                  () => _showAboutDialog(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Logout Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _handleLogout,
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

  // Settings dialogs and actions
  void _showChangePasswordDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Current Password',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'New Password',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Confirm New Password',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Password updated successfully')),
              );
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showNotificationsScreen(BuildContext context) {
    // Get the user ID from auth state
    final authState = context.read<AuthBloc>().state;
    String? userId;
    if (authState is AuthAuthenticated) {
      userId = authState.user.id;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => BlocProvider(
          create: (context) =>
              NotificationBloc()..add(LoadNotifications(userId ?? '')),
          child: const NotificationsScreen(),
        ),
      ),
    );
  }

  void _showNotificationSettings() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Notification Settings',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              SwitchListTile(
                title: const Text('Push Notifications'),
                subtitle: const Text('Receive push notifications'),
                value: true,
                onChanged: (value) {},
              ),
              SwitchListTile(
                title: const Text('Email Notifications'),
                subtitle: const Text('Receive email updates'),
                value: true,
                onChanged: (value) {},
              ),
              SwitchListTile(
                title: const Text('Message Alerts'),
                subtitle: const Text('Get notified for new messages'),
                value: true,
                onChanged: (value) {},
              ),
              SwitchListTile(
                title: const Text('Quiz Reminders'),
                subtitle: const Text('Remind me about upcoming quizzes'),
                value: false,
                onChanged: (value) {},
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLanguageSelector() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => BlocBuilder<LanguageCubit, LanguageState>(
        builder: (context, languageState) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Select Language',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Text('🇬🇧', style: TextStyle(fontSize: 24)),
                  title: const Text('English'),
                  trailing: languageState.language == AppLanguage.english
                      ? const Icon(Icons.check, color: ModernTheme.primaryBlue)
                      : null,
                  onTap: () {
                    context
                        .read<LanguageCubit>()
                        .setLanguage(AppLanguage.english);
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  leading: const Text('🇫🇷', style: TextStyle(fontSize: 24)),
                  title: const Text('Français'),
                  trailing: languageState.language == AppLanguage.french
                      ? const Icon(Icons.check, color: ModernTheme.primaryBlue)
                      : null,
                  onTap: () {
                    context
                        .read<LanguageCubit>()
                        .setLanguage(AppLanguage.french);
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  leading: const Text('🇬🇭', style: TextStyle(fontSize: 24)),
                  title: const Text('Akan (Twi)'),
                  trailing: languageState.language == AppLanguage.akan
                      ? const Icon(Icons.check, color: ModernTheme.primaryBlue)
                      : null,
                  onTap: () {
                    context.read<LanguageCubit>().setLanguage(AppLanguage.akan);
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showThemeSelector() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Select Theme',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.light_mode, color: Colors.orange),
                  title: const Text('Light'),
                  trailing: themeState.themeMode == AppThemeMode.light
                      ? const Icon(Icons.check, color: ModernTheme.primaryBlue)
                      : null,
                  onTap: () {
                    context.read<ThemeCubit>().setThemeMode(AppThemeMode.light);
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.dark_mode, color: Colors.indigo),
                  title: const Text('Dark'),
                  trailing: themeState.themeMode == AppThemeMode.dark
                      ? const Icon(Icons.check, color: ModernTheme.primaryBlue)
                      : null,
                  onTap: () {
                    context.read<ThemeCubit>().setThemeMode(AppThemeMode.dark);
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  leading:
                      const Icon(Icons.settings_suggest, color: Colors.grey),
                  title: const Text('System Default'),
                  trailing: themeState.themeMode == AppThemeMode.system
                      ? const Icon(Icons.check, color: ModernTheme.primaryBlue)
                      : null,
                  onTap: () {
                    context
                        .read<ThemeCubit>()
                        .setThemeMode(AppThemeMode.system);
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showOfflineDataManager() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Offline Data',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            _buildOfflineDataItem('Library Books', '45 MB', 12),
            _buildOfflineDataItem('Quiz Data', '8 MB', 5),
            _buildOfflineDataItem('Messages', '2 MB', 34),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Offline data cleared')),
                      );
                    },
                    child: const Text('Clear All'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Syncing data...')),
                      );
                    },
                    child: const Text('Sync Now'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOfflineDataItem(String title, String size, int items) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(child: Text(title)),
          Text('$items items',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          const SizedBox(width: 8),
          Text(size, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  void _showHelpCenter() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Padding(
          padding: const EdgeInsets.all(24),
          child: ListView(
            controller: scrollController,
            children: [
              const Text('Help Center',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              _buildFAQItem('How do I mark attendance?',
                  'Go to Attendance page, select your class, and tap on each student to mark their status.'),
              _buildFAQItem('How do I download books for offline?',
                  'In the Library, tap the download icon on any book to save it for offline reading.'),
              _buildFAQItem('How do quizzes work?',
                  'Quizzes have time limits. Answer all questions and submit before time runs out.'),
              _buildFAQItem('How do I message a teacher?',
                  'Go to Messages, tap the compose button, and select a recipient.'),
              _buildFAQItem('Can I use the app offline?',
                  'Yes! Downloaded content and previously loaded data is available offline.'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFAQItem(String question, String answer) {
    return ExpansionTile(
      title:
          Text(question, style: const TextStyle(fontWeight: FontWeight.w600)),
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(answer, style: TextStyle(color: context.textSecondary)),
        ),
      ],
    );
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: 'EduLink',
      applicationVersion: '1.0.0',
      applicationIcon: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          gradient: ModernTheme.primaryGradient,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.school, color: Colors.white, size: 32),
      ),
      children: [
        const Text(
            'EduLink is an offline-first education platform designed for Ghanaian schools.'),
        const SizedBox(height: 16),
        const Text('Features:', style: TextStyle(fontWeight: FontWeight.bold)),
        const Text('• Attendance Management'),
        const Text('• Digital Library'),
        const Text('• Quizzes & Competitions'),
        const Text('• Parent-Teacher Communication'),
        const Text('• Offline Support'),
      ],
    );
  }

  Widget _buildSettingsItemWithAction(
      IconData icon, String title, String subtitle, VoidCallback onTap) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: Colors.grey.shade700),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle,
          style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
    );
  }

  // Helper widgets for pages
  Widget _buildPageHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: context.textPrimary)),
        const SizedBox(height: 4),
        Text(subtitle,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
      ],
    );
  }

  Widget _buildSectionCard(
      {required String title, required Widget child, Widget? trailing}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 20)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600)),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildMiniStat(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 10)
        ],
      ),
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  fontSize: 24, fontWeight: FontWeight.w700, color: color)),
          const SizedBox(height: 4),
          Text(label,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Text(label,
              style: TextStyle(color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildBookItem(
      String title, String grade, String size, bool downloaded) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 48,
        height: 60,
        decoration: BoxDecoration(
          color: ModernTheme.primaryBlue.withAlpha(25),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.menu_book, color: ModernTheme.primaryBlue),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('$grade • $size'),
      trailing: IconButton(
        icon: Icon(
          downloaded ? Icons.download_done : Icons.download,
          color: downloaded ? ModernTheme.success : ModernTheme.primaryBlue,
        ),
        onPressed: () {
          if (!downloaded) {
            _startBookDownload(title, size);
          } else {
            _showBookOptions(title);
          }
        },
      ),
      onTap: () => _showBookDetails(title, grade, size, downloaded),
    );
  }

  void _startBookDownload(String title, String size) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(child: Text('Downloading "$title" ($size)...')),
          ],
        ),
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'Cancel',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );

    // Simulate download completion
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('"$title" downloaded successfully!'),
            backgroundColor: ModernTheme.success,
          ),
        );
      }
    });
  }

  void _showBookOptions(String title) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading:
                  const Icon(Icons.menu_book, color: ModernTheme.primaryBlue),
              title: const Text('Read Now'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Opening "$title"...')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.share, color: ModernTheme.accentTeal),
              title: const Text('Share'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Share options would open here')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Remove Download'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('"$title" removed from downloads')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showBookDetails(
      String title, String grade, String size, bool downloaded) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: ModernTheme.primaryBlue.withAlpha(25),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.menu_book,
                  color: ModernTheme.primaryBlue, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 18)),
                  Text(grade,
                      style:
                          TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                ],
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDetailRow(Icons.storage, 'File Size', size),
            _buildDetailRow(Icons.category, 'Category', 'Educational'),
            _buildDetailRow(Icons.language, 'Language', 'English'),
            _buildDetailRow(
              downloaded ? Icons.download_done : Icons.cloud_download,
              'Status',
              downloaded ? 'Downloaded' : 'Available Online',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          if (!downloaded)
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                _startBookDownload(title, size);
              },
              icon: const Icon(Icons.download, color: Colors.white),
              label:
                  const Text('Download', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: ModernTheme.primaryBlue,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
            )
          else
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Opening "$title"...')),
                );
              },
              icon: const Icon(Icons.menu_book, color: Colors.white),
              label: const Text('Read', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: ModernTheme.success,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey.shade600),
          const SizedBox(width: 12),
          Text('$label:', style: TextStyle(color: Colors.grey.shade600)),
          const SizedBox(width: 8),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildQuizItem(String title, String due, int questions, Color color) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            color: color.withAlpha(25),
            borderRadius: BorderRadius.circular(10)),
        child: Icon(Icons.quiz, color: color),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('$due • $questions questions'),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () => Navigator.pushNamed(context, AppConstants.routeQuizzes),
    );
  }

  Widget _buildCompetitionItem(String title, String date, String schools) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            color: ModernTheme.warning.withAlpha(25),
            borderRadius: BorderRadius.circular(10)),
        child: const Icon(Icons.emoji_events, color: ModernTheme.warning),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('$date • $schools'),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () => Navigator.pushNamed(context, AppConstants.routeQuizzes),
    );
  }

  Widget _buildMessageItem(
      String sender, String preview, String time, bool unread) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: ModernTheme.primaryBlue.withAlpha(25),
        child: Text(sender[0],
            style: const TextStyle(
                color: ModernTheme.primaryBlue, fontWeight: FontWeight.w600)),
      ),
      title: Text(sender,
          style: TextStyle(
              fontWeight: unread ? FontWeight.w700 : FontWeight.w500)),
      subtitle: Text(preview, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(time,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
          if (unread)
            Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(top: 4),
                decoration: const BoxDecoration(
                    color: ModernTheme.primaryBlue, shape: BoxShape.circle)),
        ],
      ),
      onTap: () => Navigator.pushNamed(context, AppConstants.routeMessages),
    );
  }

  Widget _buildTeacherItem(String name, String subject, String classes) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
          backgroundColor: ModernTheme.accentTeal.withAlpha(25),
          child: Text(name[0],
              style: const TextStyle(color: ModernTheme.accentTeal))),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('$subject • $classes'),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () => _showTeacherProfile(name, subject, classes),
    );
  }

  void _showTeacherProfile(String name, String subject, String classes) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: ModernTheme.accentTeal.withAlpha(25),
              child: Text(
                name[0],
                style: const TextStyle(
                  color: ModernTheme.accentTeal,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(fontSize: 18)),
                  Text(
                    subject,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDetailRow(Icons.class_, 'Assigned Classes', classes),
            _buildDetailRow(Icons.email_outlined, 'Email',
                '${name.toLowerCase().replaceAll(' ', '.')}@school.edu'),
            _buildDetailRow(Icons.phone, 'Phone', '+233 XX XXX XXXX'),
            _buildDetailRow(Icons.calendar_today, 'Joined', 'January 2023'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppConstants.routeMessages);
            },
            icon: const Icon(Icons.message, color: Colors.white, size: 18),
            label: const Text('Message', style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: ModernTheme.accentTeal,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentItem(String name, String className, String id) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
          backgroundColor: ModernTheme.primaryBlue.withAlpha(25),
          child: Text(name[0],
              style: const TextStyle(color: ModernTheme.primaryBlue))),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('$className • ID: $id'),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () => _showStudentProfile(name, className, id),
    );
  }

  void _showStudentProfile(String name, String className, String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: ModernTheme.primaryBlue.withAlpha(25),
              child: Text(
                name[0],
                style: const TextStyle(
                  color: ModernTheme.primaryBlue,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(fontSize: 18)),
                  Text(
                    className,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDetailRow(Icons.badge, 'Student ID', id),
            _buildDetailRow(Icons.school, 'Class', className),
            _buildDetailRow(Icons.trending_up, 'Current Grade', 'A'),
            _buildDetailRow(Icons.calendar_today, 'Attendance', '95%'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              setState(() => _selectedIndex = 2); // Attendance page
            },
            icon: const Icon(Icons.fact_check, color: Colors.white, size: 18),
            label: const Text('View Attendance',
                style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: ModernTheme.primaryBlue,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChildCard(
      String name, String className, int attendance, String grade) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 20)
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                  radius: 30,
                  backgroundColor: ModernTheme.primaryBlue.withAlpha(25),
                  child: Text(name[0],
                      style: const TextStyle(
                          fontSize: 24, color: ModernTheme.primaryBlue))),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700)),
                    Text(className,
                        style: TextStyle(color: Colors.grey.shade600)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                  child: _buildChildStat(
                      'Attendance', '$attendance%', ModernTheme.success)),
              const SizedBox(width: 12),
              Expanded(
                  child:
                      _buildChildStat('Grade', grade, ModernTheme.primaryBlue)),
              const SizedBox(width: 12),
              Expanded(
                  child: _buildChildStat('Rank', '#5', ModernTheme.warning)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChildStat(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: color.withAlpha(25), borderRadius: BorderRadius.circular(10)),
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w700, color: color)),
          Text(label,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
        ],
      ),
    );
  }

  Widget _buildAnalyticCard(
      String title, String value, String trend, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 10)
          ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          Row(
            children: [
              Text(value,
                  style: TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w700, color: color)),
              if (trend != '-') ...[
                const SizedBox(width: 8),
                Text(trend,
                    style: TextStyle(
                        fontSize: 12,
                        color: trend.startsWith('+')
                            ? ModernTheme.success
                            : ModernTheme.error)),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSchoolItem(String name, String district, String students) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            color: ModernTheme.primaryBlue.withAlpha(25),
            borderRadius: BorderRadius.circular(10)),
        child: const Icon(Icons.school, color: ModernTheme.primaryBlue),
      ),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('$district • $students'),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
    );
  }

  Widget _buildDistrictItem(String name, String schools, String students) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            color: ModernTheme.accentTeal.withAlpha(25),
            borderRadius: BorderRadius.circular(10)),
        child: const Icon(Icons.location_city, color: ModernTheme.accentTeal),
      ),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('$schools • $students'),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
    );
  }

  Widget _buildUserItem(String name, String role, String email) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
          backgroundColor: ModernTheme.primaryPurple.withAlpha(25),
          child: Text(name[0],
              style: const TextStyle(color: ModernTheme.primaryPurple))),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('$role • $email'),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
    );
  }

  Widget _buildAchievementItem(String emoji, String title, String description) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: ModernTheme.warning.withAlpha(25),
            borderRadius: BorderRadius.circular(12)),
        child: Text(emoji, style: const TextStyle(fontSize: 24)),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(description),
    );
  }

  Widget _buildResultItem(String competition, String result, Color color) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            color: color.withAlpha(25),
            borderRadius: BorderRadius.circular(10)),
        child: Icon(Icons.emoji_events, color: color),
      ),
      title: Text(competition,
          style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(result,
          style: TextStyle(color: color, fontWeight: FontWeight.w600)),
    );
  }

  Widget _buildStatsSection(BuildContext context, bool isMobile) {
    final stats = _getStatsForRole(context);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isMobile ? 2 : 4,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: isMobile ? 1.2 : 1.4,
      ),
      itemCount: stats.length,
      itemBuilder: (context, index) {
        final stat = stats[index];
        return _buildStatCard(
          title: stat['title'] as String,
          value: stat['value'] as String,
          icon: stat['icon'] as IconData,
          color: stat['color'] as Color,
          trend: stat['trend'] as String?,
        );
      },
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    String? trend,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withAlpha(25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              if (trend != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: trend.startsWith('+')
                        ? ModernTheme.success.withAlpha(25)
                        : ModernTheme.error.withAlpha(25),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    trend,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: trend.startsWith('+')
                          ? ModernTheme.success
                          : ModernTheme.error,
                    ),
                  ),
                ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, bool isMobile) {
    final actions = _getQuickActionsForRole(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: context.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: actions.map((action) {
            return _buildActionChip(
              label: action['label'] as String,
              icon: action['icon'] as IconData,
              color: action['color'] as Color,
              onTap: action['onTap'] as VoidCallback?,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildActionChip({
    required String label,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap ?? () {},
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(5),
                blurRadius: 10,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withAlpha(25),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Color(0xFF374151),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentActivity(BuildContext context) {
    final activities = _getRecentActivities();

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
                'Recent Activity',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F2937),
                ),
              ),
              TextButton(
                onPressed: () =>
                    setState(() => _selectedIndex = 5), // Analytics page
                child: const Text('View All'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...activities.map((activity) => _buildActivityItem(
                title: activity['title'] as String,
                subtitle: activity['subtitle'] as String,
                time: activity['time'] as String,
                icon: activity['icon'] as IconData,
                color: activity['color'] as Color,
              )),
        ],
      ),
    );
  }

  Widget _buildActivityItem({
    required String title,
    required String subtitle,
    required String time,
    required IconData icon,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleCard(BuildContext context) {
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
                'Today\'s Schedule',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F2937),
                ),
              ),
              IconButton(
                onPressed: () =>
                    setState(() => _selectedIndex = 4), // Schedule page
                icon: const Icon(Icons.calendar_today_outlined, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildScheduleItem(
              '8:00 AM', 'Morning Assembly', ModernTheme.primaryBlue),
          _buildScheduleItem(
              '9:00 AM', 'Mathematics Class', ModernTheme.accentTeal),
          _buildScheduleItem(
              '11:00 AM', 'Science Lab', ModernTheme.primaryPurple),
          _buildScheduleItem('2:00 PM', 'Staff Meeting', ModernTheme.warning),
        ],
      ),
    );
  }

  Widget _buildScheduleItem(String time, String event, Color color) {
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  event,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF374151),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation(BuildContext context) {
    final navItems = _getNavItems(context).take(5).toList();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(navItems.length, (index) {
              final item = navItems[index];
              final isSelected = _selectedIndex == index;

              return GestureDetector(
                onTap: () => setState(() => _selectedIndex = index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: EdgeInsets.symmetric(
                    horizontal: isSelected ? 16 : 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? ModernTheme.primaryBlue.withAlpha(25)
                        : null,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        item['icon'] as IconData,
                        color: isSelected
                            ? ModernTheme.primaryBlue
                            : Colors.grey.shade500,
                        size: 24,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item['label'] as String,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w500,
                          color: isSelected
                              ? ModernTheme.primaryBlue
                              : Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildFAB(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => _showFABActionSheet(context),
      backgroundColor: ModernTheme.primaryBlue,
      elevation: 8,
      child: const Icon(Icons.add_rounded, color: Colors.white),
    );
  }

  void _showFABActionSheet(BuildContext context) {
    final role = _getCurrentRole(context, listen: false);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Quick Actions',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (role == 'teacher') ...[
              _buildFABOption(
                context,
                icon: Icons.fact_check_rounded,
                label: 'Take Attendance',
                color: ModernTheme.primaryBlue,
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _selectedIndex = 2);
                },
              ),
              _buildFABOption(
                context,
                icon: Icons.quiz_rounded,
                label: 'Create Quiz',
                color: ModernTheme.primaryPurple,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, AppConstants.routeQuizzes);
                },
              ),
              _buildFABOption(
                context,
                icon: Icons.message_rounded,
                label: 'Send Message',
                color: ModernTheme.accentTeal,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, AppConstants.routeMessages);
                },
              ),
            ] else if (role == 'student') ...[
              _buildFABOption(
                context,
                icon: Icons.quiz_rounded,
                label: 'Take Quiz',
                color: ModernTheme.primaryPurple,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, AppConstants.routeQuizzes);
                },
              ),
              _buildFABOption(
                context,
                icon: Icons.menu_book_rounded,
                label: 'Browse Library',
                color: ModernTheme.primaryBlue,
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _selectedIndex = 3);
                },
              ),
            ] else if (role == 'parent') ...[
              _buildFABOption(
                context,
                icon: Icons.message_rounded,
                label: 'Message Teacher',
                color: ModernTheme.accentTeal,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, AppConstants.routeMessages);
                },
              ),
              _buildFABOption(
                context,
                icon: Icons.fact_check_rounded,
                label: 'View Attendance',
                color: ModernTheme.primaryBlue,
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _selectedIndex = 2);
                },
              ),
            ] else ...[
              _buildFABOption(
                context,
                icon: Icons.analytics_rounded,
                label: 'Generate Report',
                color: ModernTheme.primaryBlue,
                onTap: () {
                  Navigator.pop(context);
                  _showGenerateReportDialog(context);
                },
              ),
              _buildFABOption(
                context,
                icon: Icons.people_rounded,
                label: 'Add User',
                color: ModernTheme.accentTeal,
                onTap: () {
                  Navigator.pop(context);
                  _showAddUserDialog(context);
                },
              ),
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildFABOption(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withAlpha(25),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      onTap: onTap,
    );
  }

  void _showGenerateReportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Generate Report'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildReportOption('Attendance Report', Icons.fact_check),
            _buildReportOption('Academic Performance', Icons.trending_up),
            _buildReportOption('Library Usage', Icons.menu_book),
            _buildReportOption('Financial Summary', Icons.account_balance),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Widget _buildReportOption(String title, IconData icon) {
    return ListTile(
      leading: Icon(icon, color: ModernTheme.primaryBlue),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Generating $title...')),
        );
      },
    );
  }

  void _showAddUserDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Add New User'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildUserTypeOption(
                'Add Student', Icons.school, ModernTheme.primaryBlue),
            _buildUserTypeOption(
                'Add Teacher', Icons.person, ModernTheme.accentTeal),
            _buildUserTypeOption(
                'Add Parent', Icons.family_restroom, ModernTheme.primaryPurple),
            _buildUserTypeOption('Add Administrator',
                Icons.admin_panel_settings, ModernTheme.warning),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Widget _buildUserTypeOption(String title, IconData icon, Color color) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withAlpha(25),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(title),
      onTap: () {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$title form would open here')),
        );
      },
    );
  }

  void _showAddTeacherDialog(BuildContext context) {
    final nameController = TextEditingController();
    final subjectController = TextEditingController();
    final emailController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: ModernTheme.accentTeal.withAlpha(25),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.person_add, color: ModernTheme.accentTeal),
            ),
            const SizedBox(width: 12),
            const Text('Add New Teacher'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: 'Email Address',
                  prefixIcon: const Icon(Icons.email_outlined),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: subjectController,
                decoration: InputDecoration(
                  labelText: 'Subject Specialization',
                  prefixIcon: const Icon(Icons.subject),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                      'Teacher "${nameController.text}" added successfully!'),
                  backgroundColor: ModernTheme.success,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: ModernTheme.accentTeal,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Add Teacher',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // Helper Methods
  List<Map<String, dynamic>> _getNavItems(BuildContext context) {
    final role = _getCurrentRole(context);
    switch (role) {
      case 'teacher':
        return [
          {'icon': Icons.dashboard_rounded, 'label': 'Dashboard'},
          {'icon': Icons.fact_check_outlined, 'label': 'Attendance'},
          {'icon': Icons.menu_book_rounded, 'label': 'Library'},
          {'icon': Icons.assessment_rounded, 'label': 'Report Card'},
          {'icon': Icons.quiz_outlined, 'label': 'Quiz', 'badge': '2'},
          {'icon': Icons.message_outlined, 'label': 'Messages'},
          {'icon': Icons.settings_outlined, 'label': 'Settings'},
        ];
      case 'student':
        return [
          {'icon': Icons.dashboard_rounded, 'label': 'Dashboard'},
          {'icon': Icons.menu_book_rounded, 'label': 'Library'},
          {'icon': Icons.calendar_today_outlined, 'label': 'Schedule'},
          {'icon': Icons.quiz_outlined, 'label': 'Quizzes'},
          {'icon': Icons.emoji_events_outlined, 'label': 'Achievements'},
          {'icon': Icons.settings_outlined, 'label': 'Settings'},
        ];
      case 'parent':
        return [
          {'icon': Icons.dashboard_rounded, 'label': 'Dashboard'},
          {'icon': Icons.child_care_outlined, 'label': 'My Children'},
          {'icon': Icons.fact_check_outlined, 'label': 'Attendance'},
          {'icon': Icons.assessment_rounded, 'label': 'Report Card'},
          {'icon': Icons.message_outlined, 'label': 'Messages', 'badge': '3'},
          {'icon': Icons.settings_outlined, 'label': 'Settings'},
        ];
      case 'school_admin':
        return [
          {'icon': Icons.dashboard_rounded, 'label': 'Dashboard'},
          {'icon': Icons.people_outlined, 'label': 'Teachers'},
          {'icon': Icons.school_outlined, 'label': 'Students'},
          {'icon': Icons.analytics_outlined, 'label': 'Analytics'},
          {'icon': Icons.menu_book_rounded, 'label': 'Library'},
          {'icon': Icons.settings_outlined, 'label': 'Settings'},
        ];
      case 'district_officer':
        return [
          {'icon': Icons.dashboard_rounded, 'label': 'Dashboard'},
          {'icon': Icons.location_city_outlined, 'label': 'Schools'},
          {'icon': Icons.analytics_outlined, 'label': 'Reports'},
          {'icon': Icons.quiz_outlined, 'label': 'Competitions'},
          {'icon': Icons.settings_outlined, 'label': 'Settings'},
        ];
      case 'super_admin':
        return [
          {'icon': Icons.dashboard_rounded, 'label': 'Dashboard'},
          {'icon': Icons.map_outlined, 'label': 'Districts'},
          {'icon': Icons.location_city_outlined, 'label': 'Schools'},
          {'icon': Icons.people_outlined, 'label': 'Users'},
          {'icon': Icons.analytics_outlined, 'label': 'Analytics'},
          {'icon': Icons.settings_outlined, 'label': 'Settings'},
        ];
      default:
        return [
          {'icon': Icons.dashboard_rounded, 'label': 'Dashboard'},
          {'icon': Icons.settings_outlined, 'label': 'Settings'},
        ];
    }
  }

  List<Map<String, dynamic>> _getStatsForRole(BuildContext context) {
    final role = _getCurrentRole(context);
    switch (role) {
      case 'teacher':
        return [
          {
            'title': 'My Classes',
            'value': '6',
            'icon': Icons.class_outlined,
            'color': ModernTheme.primaryBlue,
            'trend': null
          },
          {
            'title': 'Students',
            'value': '187',
            'icon': Icons.people_outlined,
            'color': ModernTheme.accentTeal,
            'trend': '+12'
          },
          {
            'title': 'Attendance',
            'value': '94%',
            'icon': Icons.fact_check_outlined,
            'color': ModernTheme.success,
            'trend': '+2%'
          },
          {
            'title': 'Pending',
            'value': '8',
            'icon': Icons.assignment_outlined,
            'color': ModernTheme.warning,
            'trend': null
          },
        ];
      case 'student':
        return [
          {
            'title': 'My Courses',
            'value': '8',
            'icon': Icons.menu_book_outlined,
            'color': ModernTheme.primaryBlue,
            'trend': null
          },
          {
            'title': 'Attendance',
            'value': '96%',
            'icon': Icons.fact_check_outlined,
            'color': ModernTheme.success,
            'trend': '+1%'
          },
          {
            'title': 'Quiz Score',
            'value': '85%',
            'icon': Icons.quiz_outlined,
            'color': ModernTheme.accentTeal,
            'trend': '+5%'
          },
          {
            'title': 'Books Read',
            'value': '12',
            'icon': Icons.auto_stories_outlined,
            'color': ModernTheme.primaryPurple,
            'trend': null
          },
        ];
      case 'school_admin':
        return [
          {
            'title': 'Teachers',
            'value': '48',
            'icon': Icons.person_outlined,
            'color': ModernTheme.primaryBlue,
            'trend': '+3'
          },
          {
            'title': 'Students',
            'value': '1,247',
            'icon': Icons.school_outlined,
            'color': ModernTheme.accentTeal,
            'trend': '+24'
          },
          {
            'title': 'Attendance',
            'value': '91%',
            'icon': Icons.fact_check_outlined,
            'color': ModernTheme.success,
            'trend': '-2%'
          },
          {
            'title': 'Library Books',
            'value': '3,456',
            'icon': Icons.menu_book_outlined,
            'color': ModernTheme.primaryPurple,
            'trend': null
          },
        ];
      default:
        return [
          {
            'title': 'Total Users',
            'value': '5,432',
            'icon': Icons.people_outlined,
            'color': ModernTheme.primaryBlue,
            'trend': '+156'
          },
          {
            'title': 'Schools',
            'value': '127',
            'icon': Icons.location_city_outlined,
            'color': ModernTheme.accentTeal,
            'trend': '+8'
          },
          {
            'title': 'Districts',
            'value': '16',
            'icon': Icons.map_outlined,
            'color': ModernTheme.primaryPurple,
            'trend': null
          },
          {
            'title': 'Active Now',
            'value': '892',
            'icon': Icons.wifi_outlined,
            'color': ModernTheme.success,
            'trend': null
          },
        ];
    }
  }

  List<Map<String, dynamic>> _getQuickActionsForRole(BuildContext context) {
    final role = _getCurrentRole(context);
    switch (role) {
      case 'teacher':
        return [
          {
            'label': 'QR Attendance',
            'icon': Icons.qr_code_rounded,
            'color': ModernTheme.success,
            'onTap': () => _openQrAttendanceGenerator(context),
          },
          {
            'label': 'Take Attendance',
            'icon': Icons.fact_check_rounded,
            'color': ModernTheme.primaryBlue,
            'onTap': () =>
                setState(() => _selectedIndex = 1), // Attendance page
          },
          {
            'label': 'Create Quiz',
            'icon': Icons.quiz_rounded,
            'color': ModernTheme.primaryPurple,
            'onTap': () => setState(() => _selectedIndex = 4), // Quiz page
          },
          {
            'label': 'Message Parents',
            'icon': Icons.message_rounded,
            'color': ModernTheme.accentTeal,
            'onTap': () => setState(() => _selectedIndex = 5), // Messages page
          },
        ];
      case 'student':
        return [
          {
            'label': 'Scan Attendance',
            'icon': Icons.qr_code_scanner_rounded,
            'color': ModernTheme.success,
            'onTap': () => _openQrAttendanceScanner(context),
          },
          {
            'label': 'Browse Library',
            'icon': Icons.menu_book_rounded,
            'color': ModernTheme.primaryBlue,
            'onTap': () => setState(() => _selectedIndex = 1), // Library page
          },
          {
            'label': 'Take Quiz',
            'icon': Icons.quiz_rounded,
            'color': ModernTheme.primaryPurple,
            'onTap': () => setState(() => _selectedIndex = 3), // Quizzes page
          },
          {
            'label': 'View Schedule',
            'icon': Icons.calendar_today_rounded,
            'color': ModernTheme.accentTeal,
            'onTap': () => setState(() => _selectedIndex = 2), // Schedule page
          },
        ];
      case 'parent':
        return [
          {
            'label': 'Check Attendance',
            'icon': Icons.fact_check_rounded,
            'color': ModernTheme.primaryBlue,
            'onTap': () =>
                setState(() => _selectedIndex = 2), // Attendance page
          },
          {
            'label': 'Message Teacher',
            'icon': Icons.message_rounded,
            'color': ModernTheme.accentTeal,
            'onTap': () => setState(() => _selectedIndex = 4), // Messages page
          },
          {
            'label': 'View Report Card',
            'icon': Icons.assessment_rounded,
            'color': ModernTheme.primaryPurple,
            'onTap': () =>
                setState(() => _selectedIndex = 3), // Report Card page
          },
        ];
      default:
        return [
          {
            'label': 'View Reports',
            'icon': Icons.analytics_rounded,
            'color': ModernTheme.primaryBlue,
            'onTap': () => setState(() => _selectedIndex = 5), // Analytics page
          },
          {
            'label': 'Manage Users',
            'icon': Icons.people_rounded,
            'color': ModernTheme.accentTeal,
            'onTap': () {}, // Admin user management - to be implemented
          },
          {
            'label': 'System Settings',
            'icon': Icons.settings_rounded,
            'color': ModernTheme.primaryPurple,
            'onTap': () => setState(() => _selectedIndex = 6), // Settings page
          },
        ];
    }
  }

  List<Map<String, dynamic>> _getRecentActivities() {
    return [
      {
        'title': 'Attendance Submitted',
        'subtitle': 'Class 5A - Mathematics',
        'time': '2m ago',
        'icon': Icons.check_circle_outlined,
        'color': ModernTheme.success
      },
      {
        'title': 'New Quiz Available',
        'subtitle': 'Science Quiz - Chapter 5',
        'time': '1h ago',
        'icon': Icons.quiz_outlined,
        'color': ModernTheme.primaryPurple
      },
      {
        'title': 'Parent Message',
        'subtitle': 'Regarding field trip permission',
        'time': '3h ago',
        'icon': Icons.message_outlined,
        'color': ModernTheme.accentTeal
      },
      {
        'title': 'Library Book Added',
        'subtitle': 'Introduction to Physics',
        'time': '5h ago',
        'icon': Icons.menu_book_outlined,
        'color': ModernTheme.primaryBlue
      },
    ];
  }

  String _getPageTitle(BuildContext context) {
    final navItems = _getNavItems(context);
    if (_selectedIndex < navItems.length) {
      return navItems[_selectedIndex]['label'] as String;
    }
    return 'Dashboard';
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning!';
    if (hour < 17) return 'Good afternoon!';
    return 'Good evening!';
  }

  String _getRoleDisplayName(BuildContext context) {
    final role = _getCurrentRole(context);
    switch (role) {
      case 'teacher':
        return 'Teacher';
      case 'school_admin':
        return 'School Administrator';
      case 'student':
        return 'Student';
      case 'parent':
        return 'Parent';
      case 'district_officer':
        return 'District Officer';
      case 'super_admin':
        return 'Super Administrator';
      default:
        return 'User';
    }
  }

  String _getUserInitials(BuildContext context) {
    final name = _getCurrentUserName(context);
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
      return parts[0][0].toUpperCase();
    }
    return 'U';
  }

  String _getRoleInitials(BuildContext context) {
    final role = _getCurrentRole(context);
    switch (role) {
      case 'teacher':
        return 'T';
      case 'school_admin':
        return 'SA';
      case 'student':
        return 'S';
      case 'parent':
        return 'P';
      case 'district_officer':
        return 'DO';
      case 'super_admin':
        return 'SU';
      default:
        return 'U';
    }
  }

  void _handleLogout() {
    context.read<AuthBloc>().add(const AuthSignOutRequested());
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const ModernLoginScreen()),
    );
  }

  /// Open QR attendance generator for teachers
  void _openQrAttendanceGenerator(BuildContext context) {
    // Show class selection dialog first
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.qr_code, color: ModernTheme.primaryBlue),
            const SizedBox(width: 12),
            const Text('Select Class'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Choose a class to generate QR attendance:'),
            const SizedBox(height: 16),
            ..._getTeacherClassesForQr().map((classItem) => ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: ModernTheme.primaryBlue.withAlpha(26),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.class_, color: ModernTheme.primaryBlue),
                  ),
                  title: Text(classItem['name'] as String),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => QrAttendanceScreen(
                          isTeacher: true,
                          classId: classItem['id'] as String,
                          className: classItem['name'] as String,
                        ),
                      ),
                    );
                  },
                )),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  /// Open QR scanner for students to mark attendance
  void _openQrAttendanceScanner(BuildContext context) {
    // Get student's enrolled classes
    final classes = _getStudentClassesForQr();

    if (classes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You are not enrolled in any classes'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Show class selection dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.qr_code_scanner, color: Colors.green),
            const SizedBox(width: 12),
            const Text('Mark Attendance'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Select the class you want to mark attendance for:'),
            const SizedBox(height: 16),
            ...classes.map((classItem) => ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.green.withAlpha(26),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.class_, color: Colors.green),
                  ),
                  title: Text(classItem['name'] as String),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => QrAttendanceScreen(
                          isTeacher: false,
                          classId: classItem['id'] as String,
                          className: classItem['name'] as String,
                        ),
                      ),
                    );
                  },
                )),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  /// Get teacher's classes for QR attendance
  List<Map<String, dynamic>> _getTeacherClassesForQr() {
    if (_teacherClasses.isNotEmpty) {
      return _teacherClasses;
    }
    // Demo classes
    return [
      {'id': 'class_1', 'name': 'Grade 5A - Mathematics'},
      {'id': 'class_2', 'name': 'Grade 5B - Mathematics'},
      {'id': 'class_3', 'name': 'Grade 6A - Science'},
    ];
  }

  /// Get student's enrolled classes for QR attendance
  List<Map<String, dynamic>> _getStudentClassesForQr() {
    // In a real app, fetch from repository based on student enrollment
    return [
      {'id': 'class_1', 'name': 'Grade 5A - Mathematics'},
      {'id': 'class_2', 'name': 'Grade 5A - English'},
      {'id': 'class_3', 'name': 'Grade 5A - Science'},
    ];
  }
}
