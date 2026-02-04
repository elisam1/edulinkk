import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/services/offline_storage.dart';
import 'core/services/connectivity_service.dart';
import 'core/config/supabase_config.dart';
import 'app.dart';

/// Application entry point - Optimized for fast startup
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configure system UI immediately (non-blocking)
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  // Run the app immediately with loading state
  runApp(const EduLinkApp());
}

/// Root app widget that handles initialization
class EduLinkApp extends StatefulWidget {
  const EduLinkApp({super.key});

  @override
  State<EduLinkApp> createState() => _EduLinkAppState();
}

class _EduLinkAppState extends State<EduLinkApp> {
  bool _isInitialized = false;
  bool _hasError = false;
  String _errorMessage = '';
  bool _isOfflineMode = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      // Step 1: Initialize offline storage first (fast, local)
      await OfflineStorage.initialize();

      // Step 2: Check connectivity
      await ConnectivityService.initialize();

      // Step 3: Try to initialize Supabase (with timeout)
      if (ConnectivityService.isOnline) {
        try {
          await SupabaseConfig.initialize().timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              debugPrint(
                  'Supabase initialization timed out, continuing in offline mode');
              _isOfflineMode = true;
            },
          );
        } catch (e) {
          debugPrint('Supabase initialization failed: $e');
          _isOfflineMode = true;
        }
      } else {
        _isOfflineMode = true;
      }

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('App initialization error: $e');
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: _ErrorScreen(
          message: _errorMessage,
          onRetry: () {
            setState(() {
              _hasError = false;
              _errorMessage = '';
            });
            _initializeApp();
          },
        ),
      );
    }

    if (!_isInitialized) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: _FastSplashScreen(),
      );
    }

    return App(isOfflineMode: _isOfflineMode);
  }
}

/// Ultra-fast splash screen with minimal rendering
class _FastSplashScreen extends StatelessWidget {
  const _FastSplashScreen();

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
            ],
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.school_rounded,
                size: 80,
                color: Colors.white,
              ),
              SizedBox(height: 24),
              Text(
                'EduLink',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: -1,
                ),
              ),
              SizedBox(height: 48),
              SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Error screen with retry option
class _ErrorScreen extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorScreen({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 80,
                color: Color(0xFF6366F1),
              ),
              const SizedBox(height: 24),
              const Text(
                'Connection Issue',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
