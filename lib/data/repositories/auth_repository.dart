import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:logger/logger.dart';
import '../../core/config/supabase_config.dart';
import '../../core/constants/db_constants.dart';
import '../../core/error/failures.dart';
import '../models/user_model.dart';

/// Repository for authentication operations
///
/// Handles all authentication-related operations with Supabase
/// and manages user session data.
class AuthRepository {
  final SupabaseClient _client = SupabaseConfig.client;
  final Logger _logger = Logger();

  /// Sign in with email and password
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      _logger.i('Signing in user: $email');

      // Authenticate with Supabase
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) {
        throw const AuthFailure(message: 'Login failed. Please try again.');
      }

      // Fetch user profile from our users table
      final userData = await _client
          .from(DbConstants.usersTable)
          .select()
          .eq(DbConstants.id, response.user!.id)
          .single();

      _logger.i('User signed in successfully: ${response.user!.id}');

      return UserModel.fromJson(userData);
    } on AuthException catch (e) {
      _logger.e('Auth error: ${e.message}');
      throw AuthFailure(
        message: e.message,
        code: e.statusCode,
        error: e,
      );
    } catch (e, stackTrace) {
      _logger.e('Sign in error', error: e, stackTrace: stackTrace);
      throw AuthFailure(
        message: 'Failed to sign in. Please check your credentials.',
        error: e,
      );
    }
  }

  /// Sign up new user
  Future<UserModel> signUp({
    required String email,
    required String password,
    required String fullName,
    required String role,
    String? phone,
    String? schoolId,
    String? districtId,
  }) async {
    try {
      _logger.i('Signing up user: $email');

      // Create auth user with metadata
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': fullName,
          'role': role,
        },
      );

      if (response.user == null) {
        throw const AuthFailure(message: 'Sign up failed. Please try again.');
      }

      // Note: Profile is auto-created by database trigger
      // We just return a temporary model since email verification is needed
      _logger.i('User signed up successfully: ${response.user!.id}');

      return UserModel(
        id: response.user!.id,
        email: email,
        fullName: fullName,
        role: role,
        phoneNumber: phone,
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    } on AuthException catch (e) {
      _logger.e('Auth error: ${e.message}');
      throw AuthFailure(
        message: e.message,
        code: e.statusCode,
        error: e,
      );
    } catch (e, stackTrace) {
      _logger.e('Sign up error', error: e, stackTrace: stackTrace);
      throw AuthFailure(
        message: 'Failed to sign up. Please try again.',
        error: e,
      );
    }
  }

  /// Sign out current user
  Future<void> signOut() async {
    try {
      _logger.i('Signing out user');
      await _client.auth.signOut();
      _logger.i('User signed out successfully');
    } catch (e, stackTrace) {
      _logger.e('Sign out error', error: e, stackTrace: stackTrace);
      throw AuthFailure(
        message: 'Failed to sign out. Please try again.',
        error: e,
      );
    }
  }

  /// Get current user profile
  Future<UserModel?> getCurrentUser() async {
    try {
      final user = _client.auth.currentUser;

      if (user == null) {
        return null;
      }

      final userData = await _client
          .from(DbConstants.usersTable)
          .select()
          .eq(DbConstants.id, user.id)
          .single();

      return UserModel.fromJson(userData);
    } catch (e, stackTrace) {
      _logger.e('Get current user error', error: e, stackTrace: stackTrace);
      return null;
    }
  }

  /// Check if user is authenticated
  bool get isAuthenticated => _client.auth.currentUser != null;

  /// Get auth state changes stream
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  /// Reset password
  Future<void> resetPassword(String email) async {
    try {
      _logger.i('Resetting password for: $email');
      await _client.auth.resetPasswordForEmail(email);
      _logger.i('Password reset email sent');
    } on AuthException catch (e) {
      _logger.e('Password reset error: ${e.message}');
      throw AuthFailure(
        message: e.message,
        code: e.statusCode,
        error: e,
      );
    } catch (e, stackTrace) {
      _logger.e('Password reset error', error: e, stackTrace: stackTrace);
      throw AuthFailure(
        message: 'Failed to reset password. Please try again.',
        error: e,
      );
    }
  }

  /// Update user password
  Future<void> updatePassword(String newPassword) async {
    try {
      _logger.i('Updating user password');
      await _client.auth.updateUser(UserAttributes(password: newPassword));
      _logger.i('Password updated successfully');
    } on AuthException catch (e) {
      _logger.e('Update password error: ${e.message}');
      throw AuthFailure(
        message: e.message,
        code: e.statusCode,
        error: e,
      );
    } catch (e, stackTrace) {
      _logger.e('Update password error', error: e, stackTrace: stackTrace);
      throw AuthFailure(
        message: 'Failed to update password. Please try again.',
        error: e,
      );
    }
  }
}
