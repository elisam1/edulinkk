import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/theme/modern_theme.dart';
import 'core/config/app_config.dart';
import 'core/constants/app_constants.dart';
import 'core/services/connectivity_service.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/library_repository.dart';
import 'data/repositories/attendance_repository.dart';
import 'data/repositories/message_repository.dart';
import 'data/repositories/quiz_repository.dart';
import 'data/datasources/local/library_local_datasource.dart';
import 'data/datasources/local/attendance_local_datasource.dart';
import 'data/datasources/local/message_local_datasource.dart';
import 'data/datasources/local/quiz_local_datasource.dart';
import 'data/datasources/remote/library_remote_datasource.dart';
import 'data/datasources/remote/attendance_remote_datasource.dart';
import 'data/datasources/remote/message_remote_datasource.dart';
import 'data/datasources/remote/quiz_remote_datasource.dart';
import 'features/auth/bloc/auth_bloc.dart' as auth;
import 'features/library/bloc/library_bloc.dart';
import 'features/attendance/bloc/attendance_bloc.dart';
import 'features/messages/bloc/message_bloc.dart';
import 'features/quiz/bloc/quiz_bloc.dart';
import 'features/theme/cubit/theme_cubit.dart';
import 'features/localization/cubit/language_cubit.dart';
import 'features/auth/screens/modern_login_screen.dart';
import 'features/dashboard/screens/modern_dashboard.dart';
import 'features/attendance/screens/attendance_screen.dart';
import 'features/library/screens/kindle_library_screen.dart';
import 'features/profile/screens/profile_screen.dart';
import 'features/messages/screens/messages_screen.dart';
import 'features/quiz/screens/modern_quizzes_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

/// Main application widget
///
/// This sets up:
/// - Material App configuration
/// - Theme
/// - Routing
/// - BLoC providers
/// - Offline mode handling
class App extends StatefulWidget {
  final bool isOfflineMode;

  const App({super.key, this.isOfflineMode = false});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late bool _isOffline;

  // Repositories (initialized lazily)
  LibraryRepository? _libraryRepository;
  AttendanceRepository? _attendanceRepository;
  MessageRepository? _messageRepository;
  QuizRepository? _quizRepository;

  @override
  void initState() {
    super.initState();
    _isOffline = widget.isOfflineMode;
    _initializeRepositories();

    // Listen for connectivity changes
    ConnectivityService.onlineStream.listen((isOnline) {
      if (mounted) {
        setState(() {
          _isOffline = !isOnline;
        });
      }
    });
  }

  Future<void> _initializeRepositories() async {
    try {
      final supabaseClient = Supabase.instance.client;

      // Initialize local datasources
      final libraryLocalDatasource = LibraryLocalDatasource();
      await libraryLocalDatasource.init();

      final attendanceLocalDatasource = AttendanceLocalDatasource();
      await attendanceLocalDatasource.init();

      final messageLocalDatasource = MessageLocalDatasource();
      await messageLocalDatasource.init();

      final quizLocalDatasource = QuizLocalDatasource();
      await quizLocalDatasource.init();

      // Initialize remote datasources
      final libraryRemoteDatasource = LibraryRemoteDatasource(supabaseClient);
      final attendanceRemoteDatasource =
          AttendanceRemoteDatasource(supabaseClient);
      final messageRemoteDatasource = MessageRemoteDatasource(supabaseClient);
      final quizRemoteDatasource = QuizRemoteDatasource(supabaseClient);

      // Initialize repositories
      _libraryRepository = LibraryRepository(
        localDatasource: libraryLocalDatasource,
        remoteDatasource: libraryRemoteDatasource,
      );

      _attendanceRepository = AttendanceRepository(
        localDatasource: attendanceLocalDatasource,
        remoteDatasource: attendanceRemoteDatasource,
      );

      _messageRepository = MessageRepository(
        localDatasource: messageLocalDatasource,
        remoteDatasource: messageRemoteDatasource,
      );

      _quizRepository = QuizRepository(
        localDatasource: quizLocalDatasource,
        remoteDatasource: quizRemoteDatasource,
      );

      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      debugPrint('Error initializing repositories: $e');
      // Continue without repositories - they'll be null
      if (mounted) {
        setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Theme Cubit - available throughout the app
        BlocProvider(
          create: (context) => ThemeCubit(),
        ),
        // Language Cubit - available throughout the app
        BlocProvider(
          create: (context) => LanguageCubit(),
        ),
        // Auth BLoC - available throughout the app
        BlocProvider(
          create: (context) => auth.AuthBloc(
            authRepository: AuthRepository(),
          )..add(const auth.AuthCheckRequested()),
        ),
        // Library BLoC
        if (_libraryRepository != null)
          BlocProvider(
            create: (context) => LibraryBloc(repository: _libraryRepository!),
          ),
        // Attendance BLoC
        if (_attendanceRepository != null)
          BlocProvider(
            create: (context) =>
                AttendanceBloc(repository: _attendanceRepository!),
          ),
        // Message BLoC
        if (_messageRepository != null)
          BlocProvider(
            create: (context) => MessageBloc(repository: _messageRepository!),
          ),
        // Quiz BLoC
        if (_quizRepository != null)
          BlocProvider(
            create: (context) => QuizBloc(repository: _quizRepository!),
          ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          return BlocBuilder<LanguageCubit, LanguageState>(
            builder: (context, languageState) {
              return MaterialApp(
                title: AppConfig.appName,
                debugShowCheckedModeBanner: false,
                theme: ModernTheme.lightTheme,
                darkTheme: ModernTheme.darkTheme,
                themeMode: themeState.effectiveThemeMode,
                // Only use English locale for Material/Cupertino as 'ak' and 'fr' need proper setup
                // The app handles translations via AppStrings
                locale: const Locale(
                    'en'), // Always use English for Material components
                supportedLocales: const [
                  Locale('en'), // English
                ],
                localizationsDelegates: const [
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],

                // Initial route based on auth state
                home: BlocBuilder<auth.AuthBloc, auth.AuthState>(
                  builder: (context, state) {
                    Widget screen;

                    if (state is auth.AuthLoading ||
                        state is auth.AuthInitial) {
                      screen = const _SplashScreen();
                    } else if (state is auth.AuthAuthenticated) {
                      screen = const ModernDashboard();
                    } else {
                      screen = const ModernLoginScreen();
                    }

                    // Wrap with offline banner if needed
                    return _isOffline ? _OfflineWrapper(child: screen) : screen;
                  },
                ),

                // Named routes
                routes: {
                  AppConstants.routeLogin: (context) =>
                      const ModernLoginScreen(),
                  AppConstants.routeDashboard: (context) =>
                      const ModernDashboard(),
                  AppConstants.routeAttendance: (context) =>
                      const AttendanceScreen(),
                  AppConstants.routeLibrary: (context) =>
                      const KindleLibraryScreen(),
                  AppConstants.routeProfile: (context) => const ProfileScreen(),
                  AppConstants.routeMessages: (context) =>
                      const MessagesScreen(),
                  AppConstants.routeQuizzes: (context) =>
                      const ModernQuizzesScreen(),
                },

                // Route error handler
                onUnknownRoute: (settings) {
                  return MaterialPageRoute(
                    builder: (context) => const Scaffold(
                      body: Center(
                        child: Text('Page not found'),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

/// Wrapper that shows offline banner at the top
class _OfflineWrapper extends StatelessWidget {
  final Widget child;

  const _OfflineWrapper({required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
          color: Colors.orange.shade700,
          child: SafeArea(
            bottom: false,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.cloud_off, size: 16, color: Colors.white),
                const SizedBox(width: 8),
                const Text(
                  'Offline Mode - Changes will sync when online',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}

/// Splash screen shown during initial auth check
class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF6366F1),
              Color(0xFF8B5CF6),
              Color(0xFFA855F7),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated Logo Container
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(25),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withAlpha(30),
                      blurRadius: 40,
                      spreadRadius: 15,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.school_rounded,
                  size: 80,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                AppConfig.appName,
                style: const TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Public Schools Management System',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withAlpha(200),
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 56),
              SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: Colors.white.withAlpha(200),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
