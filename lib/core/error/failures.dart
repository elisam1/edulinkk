/// Base class for all failures in the app
///
/// Using the failure pattern helps us handle errors consistently
/// across the entire application.
abstract class Failure {
  final String message;
  final String? code;
  final dynamic error;

  const Failure({required this.message, this.code, this.error});

  @override
  String toString() => message;
}

/// Server-related failures (Supabase API errors)
class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.code, super.error});
}

/// Network connectivity failures
class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'No internet connection',
    super.code,
    super.error,
  });
}

/// Authentication failures
class AuthFailure extends Failure {
  const AuthFailure({required super.message, super.code, super.error});
}

/// Authorization failures (insufficient permissions)
class PermissionFailure extends Failure {
  const PermissionFailure({
    super.message = 'You do not have permission to perform this action',
    super.code,
    super.error,
  });
}

/// Local storage failures (Hive errors)
class CacheFailure extends Failure {
  const CacheFailure({required super.message, super.code, super.error});
}

/// Validation failures (form validation, data validation)
class ValidationFailure extends Failure {
  const ValidationFailure({required super.message, super.code, super.error});
}

/// Sync failures (when offline data sync fails)
class SyncFailure extends Failure {
  const SyncFailure({required super.message, super.code, super.error});
}

/// Generic failure for unexpected errors
class UnexpectedFailure extends Failure {
  const UnexpectedFailure({
    super.message = 'An unexpected error occurred',
    super.code,
    super.error,
  });
}
