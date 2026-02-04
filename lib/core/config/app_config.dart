/// Core application configuration and environment variables
///
/// This class holds all configuration values for the app.
/// In production, these should come from environment variables or secure storage.
class AppConfig {
  // Supabase Configuration
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://dbomoelldbyvcrivotjn.supabase.co',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImRib21vZWxsZGJ5dmNyaXZvdGpuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njk2MDAyMTIsImV4cCI6MjA4NTE3NjIxMn0.sgBpveVHzq5iOn_-8T-UQPykq69pjrHPMdD54SG9tWQ',
  );

  // App Information
  static const String appName = 'EduLink';
  static const String appVersion = '1.0.0';

  // Feature Flags - Control which modules are enabled
  static const bool enableAttendanceModule = true;
  static const bool enableLibraryModule = true;
  static const bool enableQuizModule = false; // Coming in Phase 2

  // Offline Sync Configuration
  static const Duration syncInterval = Duration(minutes: 15);
  static const int maxOfflineDays = 7;

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Session Configuration
  static const Duration sessionTimeout = Duration(hours: 8);

  // File Upload Limits (in MB)
  static const int maxImageSize = 5;
  static const int maxDocumentSize = 10;

  // Environment
  static const String environment = String.fromEnvironment(
    'ENVIRONMENT',
    defaultValue: 'development',
  );

  static bool get isProduction => environment == 'production';
  static bool get isDevelopment => environment == 'development';
}
