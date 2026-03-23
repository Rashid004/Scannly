import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/exceptions/auth_exception.dart';
import '../../core/exceptions/network_exception.dart';
import '../../core/utils/logger.dart';
import '../services/supabase_service.dart';

class AuthRepository {
  final _auth = SupabaseService.auth;
  final _client = SupabaseService.client;

  User? get currentUser => _auth.currentUser;

  Stream<AuthState> get authStateStream => _auth.onAuthStateChange;

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithPassword(email: email, password: password);
    } on AuthException catch (e) {
      appLogger.e('Sign in failed', error: e);
      throw _mapAuthError(e.message);
    } catch (e) {
      throw NetworkException('Sign in failed. Please try again.');
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final response = await _auth.signUp(
        email: email,
        password: password,
        data: {'name': name},
      );

      if (response.user != null) {
        // Create profile record
        await _client.from('profiles').upsert({
          'id': response.user!.id,
          'name': name,
          'email': email,
        });
      }
    } on AuthException catch (e) {
      appLogger.e('Sign up failed', error: e);
      throw _mapAuthError(e.message);
    } catch (e) {
      throw NetworkException('Sign up failed. Please try again.');
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw NetworkException('Sign out failed. Please try again.');
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _auth.resetPasswordForEmail(email);
    } on AuthException catch (e) {
      throw _mapAuthError(e.message);
    } catch (e) {
      throw NetworkException('Password reset failed. Please try again.');
    }
  }

  AppException _mapAuthError(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('invalid') || lower.contains('credentials')) {
      return AuthException.invalidCredentials();
    }
    if (lower.contains('already registered') || lower.contains('already exists')) {
      return AuthException.emailAlreadyInUse();
    }
    if (lower.contains('password')) {
      return AuthException.weakPassword();
    }
    return AuthException(message);
  }
}
