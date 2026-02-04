import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:logger/logger.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../core/error/failures.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// Authentication BLoC
///
/// Manages authentication state and operations throughout the app.
/// This is the single source of truth for authentication status.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;
  final Logger _logger = Logger();
  StreamSubscription<supabase.AuthState>? _authStateSubscription;

  AuthBloc({required this.authRepository}) : super(const AuthInitial()) {
    // Register event handlers
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthSignInRequested>(_onAuthSignInRequested);
    on<AuthSignUpRequested>(_onAuthSignUpRequested);
    on<AuthSignOutRequested>(_onAuthSignOutRequested);
    on<AuthPasswordResetRequested>(_onAuthPasswordResetRequested);
    on<_AuthStateChanged>(_onAuthStateChanged);

    // Listen to Supabase auth state changes for session persistence
    _listenToAuthStateChanges();
  }

  /// Listen to Supabase auth state changes
  void _listenToAuthStateChanges() {
    _authStateSubscription =
        supabase.Supabase.instance.client.auth.onAuthStateChange.listen(
      (data) {
        final event = data.event;
        _logger.i('Auth state changed: $event');

        if (event == supabase.AuthChangeEvent.signedIn ||
            event == supabase.AuthChangeEvent.tokenRefreshed ||
            event == supabase.AuthChangeEvent.initialSession) {
          // User signed in or session restored
          add(const _AuthStateChanged(isAuthenticated: true));
        } else if (event == supabase.AuthChangeEvent.signedOut) {
          // User signed out
          add(const _AuthStateChanged(isAuthenticated: false));
        }
      },
      onError: (error) {
        _logger.e('Auth state stream error: $error');
      },
    );
  }

  /// Handle auth state changes from Supabase listener
  Future<void> _onAuthStateChanged(
    _AuthStateChanged event,
    Emitter<AuthState> emit,
  ) async {
    // Don't process if already in the correct state
    if (event.isAuthenticated && state is AuthAuthenticated) return;
    if (!event.isAuthenticated && state is AuthUnauthenticated) return;

    if (event.isAuthenticated) {
      try {
        final user = await authRepository.getCurrentUser();
        if (user != null && user.isActive) {
          _logger.i('Session restored for: ${user.email}');
          emit(AuthAuthenticated(user: user));
        } else {
          emit(const AuthUnauthenticated());
        }
      } catch (e) {
        _logger.e('Error restoring session: $e');
        emit(const AuthUnauthenticated());
      }
    } else {
      emit(const AuthUnauthenticated());
    }
  }

  /// Check if user is already authenticated (on app start)
  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      _logger.i('Checking authentication status');
      emit(const AuthLoading());

      // First check if there's an existing session
      final session = supabase.Supabase.instance.client.auth.currentSession;

      if (session != null) {
        _logger.i('Found existing session, expires at: ${session.expiresAt}');

        // Check if session is expired
        final expiresAt =
            DateTime.fromMillisecondsSinceEpoch(session.expiresAt! * 1000);
        if (expiresAt.isAfter(DateTime.now())) {
          // Session is valid, get user data
          final user = await authRepository.getCurrentUser();
          if (user != null && user.isActive) {
            _logger.i('User authenticated from session: ${user.email}');
            emit(AuthAuthenticated(user: user));
            return;
          }
        } else {
          _logger.i('Session expired, attempting refresh...');
          // Try to refresh the session
          try {
            await supabase.Supabase.instance.client.auth.refreshSession();
            final user = await authRepository.getCurrentUser();
            if (user != null && user.isActive) {
              _logger.i('Session refreshed for: ${user.email}');
              emit(AuthAuthenticated(user: user));
              return;
            }
          } catch (e) {
            _logger.w('Session refresh failed: $e');
          }
        }
      }

      // Fallback to checking if user is authenticated via repository
      if (authRepository.isAuthenticated) {
        final user = await authRepository.getCurrentUser();

        if (user != null && user.isActive) {
          _logger.i('User is authenticated: ${user.email}');
          emit(AuthAuthenticated(user: user));
        } else {
          _logger.i('User not found or inactive');
          emit(const AuthUnauthenticated());
        }
      } else {
        _logger.i('User not authenticated');
        emit(const AuthUnauthenticated());
      }
    } catch (e) {
      _logger.e('Auth check error: $e');
      emit(const AuthUnauthenticated());
    }
  }

  /// Handle sign in
  Future<void> _onAuthSignInRequested(
    AuthSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      _logger.i('Sign in requested for: ${event.email}');
      emit(const AuthLoading());

      final user = await authRepository.signIn(
        email: event.email,
        password: event.password,
      );

      if (!user.isActive) {
        _logger.w('User account is inactive: ${user.email}');
        emit(const AuthError(
          message:
              'Your account has been deactivated. Please contact your administrator.',
        ));
        return;
      }

      _logger.i('Sign in successful: ${user.email}');
      emit(AuthAuthenticated(user: user));
    } on AuthFailure catch (e) {
      _logger.e('Sign in failed: ${e.message}');
      emit(AuthError(message: e.message));
    } catch (e) {
      _logger.e('Unexpected sign in error: $e');
      emit(const AuthError(
          message: 'An unexpected error occurred. Please try again.'));
    }
  }

  /// Handle sign up
  Future<void> _onAuthSignUpRequested(
    AuthSignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      _logger.i('Sign up requested for: ${event.email}');
      emit(const AuthLoading());

      await authRepository.signUp(
        email: event.email,
        password: event.password,
        fullName: event.fullName,
        role: event.role,
        phone: event.phone,
      );

      _logger.i('Sign up successful: ${event.email}');
      emit(const AuthSignUpSuccess());
    } on AuthFailure catch (e) {
      _logger.e('Sign up failed: ${e.message}');
      emit(AuthError(message: e.message));
    } catch (e) {
      _logger.e('Unexpected sign up error: $e');
      emit(const AuthError(
          message: 'An unexpected error occurred. Please try again.'));
    }
  }

  /// Handle sign out
  Future<void> _onAuthSignOutRequested(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      _logger.i('Sign out requested');
      emit(const AuthLoading());

      await authRepository.signOut();

      _logger.i('Sign out successful');
      emit(const AuthUnauthenticated());
    } on AuthFailure catch (e) {
      _logger.e('Sign out failed: ${e.message}');
      emit(AuthError(message: e.message));
    } catch (e) {
      _logger.e('Unexpected sign out error: $e');
      emit(const AuthError(message: 'Failed to sign out. Please try again.'));
    }
  }

  /// Handle password reset
  Future<void> _onAuthPasswordResetRequested(
    AuthPasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      _logger.i('Password reset requested for: ${event.email}');
      emit(const AuthLoading());

      await authRepository.resetPassword(event.email);

      _logger.i('Password reset email sent');
      emit(const AuthPasswordResetSent());
    } on AuthFailure catch (e) {
      _logger.e('Password reset failed: ${e.message}');
      emit(AuthError(message: e.message));
    } catch (e) {
      _logger.e('Unexpected password reset error: $e');
      emit(const AuthError(
          message: 'Failed to send password reset email. Please try again.'));
    }
  }

  @override
  Future<void> close() {
    _authStateSubscription?.cancel();
    return super.close();
  }
}
