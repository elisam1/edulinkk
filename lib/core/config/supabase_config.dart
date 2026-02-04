import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:logger/logger.dart';
import 'app_config.dart';

/// Supabase client instance for the entire app
/// Access anywhere using: SupabaseConfig.client
class SupabaseConfig {
  static final Logger _logger = Logger();

  /// The Supabase client singleton
  static SupabaseClient get client => Supabase.instance.client;

  /// Initialize Supabase
  /// Call this once in main() before runApp()
  static Future<void> initialize() async {
    try {
      _logger.i('Initializing Supabase...');

      await Supabase.initialize(
        url: AppConfig.supabaseUrl,
        anonKey: AppConfig.supabaseAnonKey,
        authOptions: FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce, // More secure auth flow
          autoRefreshToken: true,
          localStorage: SharedPreferencesLocalStorage(
            persistSessionKey: 'sb-edulink-auth-token',
          ),
        ),
        realtimeClientOptions: const RealtimeClientOptions(
          logLevel: RealtimeLogLevel.info,
        ),
      );

      _logger.i('Supabase initialized successfully');
    } catch (e, stackTrace) {
      _logger.e(
        'Failed to initialize Supabase',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Check if user is authenticated
  static bool get isAuthenticated => client.auth.currentUser != null;

  /// Get current user
  static User? get currentUser => client.auth.currentUser;

  /// Get current user ID
  static String? get currentUserId => client.auth.currentUser?.id;
}
