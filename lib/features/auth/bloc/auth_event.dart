part of 'auth_bloc.dart';

/// Base class for all authentication events
abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Event to check authentication status on app start
class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

/// Event to sign in user
class AuthSignInRequested extends AuthEvent {
  final String email;
  final String password;

  const AuthSignInRequested({
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [email, password];
}

/// Event to sign out user
class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}

/// Event to reset password
class AuthPasswordResetRequested extends AuthEvent {
  final String email;

  const AuthPasswordResetRequested({required this.email});

  @override
  List<Object?> get props => [email];
}

/// Event to sign up new user
class AuthSignUpRequested extends AuthEvent {
  final String email;
  final String password;
  final String fullName;
  final String role;
  final String? phone;

  const AuthSignUpRequested({
    required this.email,
    required this.password,
    required this.fullName,
    required this.role,
    this.phone,
  });

  @override
  List<Object?> get props => [email, password, fullName, role, phone];
}

/// Internal event triggered by Supabase auth state changes
/// Used to handle session restoration and token refresh
class _AuthStateChanged extends AuthEvent {
  final bool isAuthenticated;

  const _AuthStateChanged({required this.isAuthenticated});

  @override
  List<Object?> get props => [isAuthenticated];
}
