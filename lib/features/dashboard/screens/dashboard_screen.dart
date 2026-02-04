import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/screens/login_screen.dart';
import '../../../data/models/user_model.dart';
import '../../../core/constants/app_constants.dart';

/// Main dashboard screen that shows different content based on user role
class DashboardScreen extends StatelessWidget {
  final bool demoMode;
  final String? demoRole;

  const DashboardScreen({
    super.key,
    this.demoMode = false,
    this.demoRole,
  });

  @override
  Widget build(BuildContext context) {
    // Demo mode - create a fake user
    if (demoMode && demoRole != null) {
      final demoUser = UserModel(
        id: 'demo-user-123',
        email: 'demo@edulink.com',
        fullName: 'Demo User',
        role: demoRole!,
        schoolId: 'demo-school-123',
        isActive: true,
        createdAt: DateTime.now(),
      );

      return _buildDashboardForRole(context, demoUser, isDemoMode: true);
    }

    // Normal authenticated mode
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is! AuthAuthenticated) {
          return const Scaffold(
            body: Center(child: Text('Not authenticated')),
          );
        }

        final user = state.user;
        return _buildDashboardForRole(context, user, isDemoMode: false);
      },
    );
  }

  Widget _buildDashboardForRole(BuildContext context, UserModel user,
      {required bool isDemoMode}) {
    // Route to role-specific dashboard
    switch (user.role) {
      case AppConstants.roleTeacher:
        return TeacherDashboard(user: user, isDemoMode: isDemoMode);
      case AppConstants.roleSchoolAdmin:
        return SchoolAdminDashboard(user: user, isDemoMode: isDemoMode);
      case AppConstants.roleStudent:
        return StudentDashboard(user: user, isDemoMode: isDemoMode);
      case AppConstants.roleParent:
        return ParentDashboard(user: user, isDemoMode: isDemoMode);
      case AppConstants.roleDistrictOfficer:
        return DistrictOfficerDashboard(user: user, isDemoMode: isDemoMode);
      case AppConstants.roleSuperAdmin:
        return SuperAdminDashboard(user: user, isDemoMode: isDemoMode);
      default:
        return const Scaffold(
          body: Center(child: Text('Unknown user role')),
        );
    }
  }
}

/// Teacher Dashboard
class TeacherDashboard extends StatelessWidget {
  final UserModel user;
  final bool isDemoMode;

  const TeacherDashboard(
      {super.key, required this.user, this.isDemoMode = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Teacher Dashboard'),
            if (isDemoMode) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.orange,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('DEMO',
                    style: TextStyle(fontSize: 12, color: Colors.white)),
              ),
            ],
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () {
              // Navigate to profile
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              if (isDemoMode) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              } else {
                _showLogoutDialog(context);
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back, ${user.fullName}!',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Manage your classes and student attendance',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Quick Actions
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _DashboardCard(
                  icon: Icons.check_circle,
                  title: 'Mark Attendance',
                  subtitle: 'Record student attendance',
                  color: Colors.green,
                  onTap: () {
                    Navigator.pushNamed(context, AppConstants.routeAttendance);
                  },
                ),
                _DashboardCard(
                  icon: Icons.library_books,
                  title: 'Digital Library',
                  subtitle: 'Access resources',
                  color: Colors.blue,
                  onTap: () {
                    Navigator.pushNamed(context, AppConstants.routeLibrary);
                  },
                ),
                _DashboardCard(
                  icon: Icons.people,
                  title: 'My Classes',
                  subtitle: 'View your classes',
                  color: Colors.orange,
                  onTap: () {
                    // Navigate to classes
                  },
                ),
                _DashboardCard(
                  icon: Icons.analytics,
                  title: 'Reports',
                  subtitle: 'View attendance reports',
                  color: Colors.purple,
                  onTap: () {
                    // Navigate to reports
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Today's Summary
            Text(
              'Today\'s Summary',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _SummaryRow(
                      label: 'Classes Today',
                      value: '4',
                      icon: Icons.class_,
                    ),
                    const Divider(),
                    _SummaryRow(
                      label: 'Attendance Marked',
                      value: '2/4',
                      icon: Icons.check_box,
                    ),
                    const Divider(),
                    _SummaryRow(
                      label: 'Total Students',
                      value: '120',
                      icon: Icons.people,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// School Admin Dashboard
class SchoolAdminDashboard extends StatelessWidget {
  final UserModel user;
  final bool isDemoMode;

  const SchoolAdminDashboard(
      {super.key, required this.user, this.isDemoMode = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('School Admin Dashboard'),
            if (isDemoMode) ...[const SizedBox(width: 8), _DemoBadge()],
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              if (isDemoMode) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              } else {
                _showLogoutDialog(context);
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome, ${user.fullName}!',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Manage your school operations',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Administration',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _DashboardCard(
                  icon: Icons.people,
                  title: 'Manage Teachers',
                  subtitle: 'Add and manage staff',
                  color: Colors.blue,
                  onTap: () {},
                ),
                _DashboardCard(
                  icon: Icons.school,
                  title: 'Manage Students',
                  subtitle: 'Student records',
                  color: Colors.green,
                  onTap: () {},
                ),
                _DashboardCard(
                  icon: Icons.check_circle,
                  title: 'Attendance Overview',
                  subtitle: 'School-wide attendance',
                  color: Colors.orange,
                  onTap: () {
                    Navigator.pushNamed(context, AppConstants.routeAttendance);
                  },
                ),
                _DashboardCard(
                  icon: Icons.library_books,
                  title: 'Library Management',
                  subtitle: 'Manage resources',
                  color: Colors.purple,
                  onTap: () {
                    Navigator.pushNamed(context, AppConstants.routeLibrary);
                  },
                ),
                _DashboardCard(
                  icon: Icons.analytics,
                  title: 'Reports & Analytics',
                  subtitle: 'View school statistics',
                  color: Colors.red,
                  onTap: () {},
                ),
                _DashboardCard(
                  icon: Icons.settings,
                  title: 'Settings',
                  subtitle: 'School configuration',
                  color: Colors.grey,
                  onTap: () {},
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Student Dashboard
class StudentDashboard extends StatelessWidget {
  final UserModel user;
  final bool isDemoMode;

  const StudentDashboard(
      {super.key, required this.user, this.isDemoMode = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Student Dashboard'),
            if (isDemoMode) ...[const SizedBox(width: 8), _DemoBadge()],
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              if (isDemoMode) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              } else {
                _showLogoutDialog(context);
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello, ${user.fullName}!',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Keep learning and growing',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'My Learning',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _DashboardCard(
                  icon: Icons.library_books,
                  title: 'Digital Library',
                  subtitle: 'Browse books',
                  color: Colors.blue,
                  onTap: () {
                    Navigator.pushNamed(context, AppConstants.routeLibrary);
                  },
                ),
                _DashboardCard(
                  icon: Icons.calendar_today,
                  title: 'My Attendance',
                  subtitle: 'View attendance',
                  color: Colors.green,
                  onTap: () {},
                ),
                _DashboardCard(
                  icon: Icons.quiz,
                  title: 'Quizzes',
                  subtitle: 'Take quizzes',
                  color: Colors.orange,
                  onTap: () {},
                ),
                _DashboardCard(
                  icon: Icons.emoji_events,
                  title: 'Competitions',
                  subtitle: 'Join competitions',
                  color: Colors.purple,
                  onTap: () {},
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Parent Dashboard
class ParentDashboard extends StatelessWidget {
  final UserModel user;
  final bool isDemoMode;

  const ParentDashboard(
      {super.key, required this.user, this.isDemoMode = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Parent Dashboard'),
            if (isDemoMode) ...[const SizedBox(width: 8), _DemoBadge()],
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              if (isDemoMode) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              } else {
                _showLogoutDialog(context);
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome, ${user.fullName}!',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Monitor your child\'s progress',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            Text(
              'My Children',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),

            // This would be populated with actual children data
            Card(
              child: ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.person),
                ),
                title: const Text('Child Name'),
                subtitle: const Text('Grade 5A'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {},
              ),
            ),
            const SizedBox(height: 24),

            Text(
              'Quick Access',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _DashboardCard(
                  icon: Icons.check_circle,
                  title: 'Attendance',
                  subtitle: 'View attendance',
                  color: Colors.green,
                  onTap: () {},
                ),
                _DashboardCard(
                  icon: Icons.notifications,
                  title: 'Notifications',
                  subtitle: 'School updates',
                  color: Colors.blue,
                  onTap: () {},
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// District Officer Dashboard
class DistrictOfficerDashboard extends StatelessWidget {
  final UserModel user;
  final bool isDemoMode;

  const DistrictOfficerDashboard(
      {super.key, required this.user, this.isDemoMode = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('District Dashboard'),
            if (isDemoMode) ...[const SizedBox(width: 8), _DemoBadge()],
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              if (isDemoMode) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              } else {
                _showLogoutDialog(context);
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'District Overview',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Managing ${user.fullName}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _DashboardCard(
                  icon: Icons.school,
                  title: 'Schools',
                  subtitle: 'Manage schools',
                  color: Colors.blue,
                  onTap: () {},
                ),
                _DashboardCard(
                  icon: Icons.analytics,
                  title: 'District Analytics',
                  subtitle: 'View statistics',
                  color: Colors.green,
                  onTap: () {},
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Super Admin Dashboard
class SuperAdminDashboard extends StatelessWidget {
  final UserModel user;
  final bool isDemoMode;

  const SuperAdminDashboard(
      {super.key, required this.user, this.isDemoMode = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('System Administration'),
            if (isDemoMode) ...[const SizedBox(width: 8), _DemoBadge()],
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              if (isDemoMode) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              } else {
                _showLogoutDialog(context);
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'System Administration',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Nationwide management console',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _DashboardCard(
                  icon: Icons.location_city,
                  title: 'Districts',
                  subtitle: 'Manage districts',
                  color: Colors.blue,
                  onTap: () {},
                ),
                _DashboardCard(
                  icon: Icons.school,
                  title: 'All Schools',
                  subtitle: 'Nationwide view',
                  color: Colors.green,
                  onTap: () {},
                ),
                _DashboardCard(
                  icon: Icons.people,
                  title: 'User Management',
                  subtitle: 'Manage all users',
                  color: Colors.orange,
                  onTap: () {},
                ),
                _DashboardCard(
                  icon: Icons.analytics,
                  title: 'National Analytics',
                  subtitle: 'System-wide stats',
                  color: Colors.purple,
                  onTap: () {},
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Reusable dashboard card widget
class _DashboardCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _DashboardCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 48,
                color: color,
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Summary row widget
class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _SummaryRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }
}

/// Logout confirmation dialog
void _showLogoutDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Logout'),
      content: const Text('Are you sure you want to logout?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            context.read<AuthBloc>().add(const AuthSignOutRequested());
          },
          child: const Text('Logout'),
        ),
      ],
    ),
  );
}

/// Demo mode badge widget
class _DemoBadge extends StatelessWidget {
  const _DemoBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.orange,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        'DEMO',
        style: TextStyle(
            fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }
}
