import 'app_exception.dart';

class AuthException extends AppException {
  const AuthException(super.message, {super.code});

  factory AuthException.invalidCredentials() =>
      const AuthException('Invalid email or password.', code: 'invalid_credentials');

  factory AuthException.emailAlreadyInUse() =>
      const AuthException('An account with this email already exists.', code: 'email_in_use');

  factory AuthException.weakPassword() =>
      const AuthException('Password must be at least 8 characters.', code: 'weak_password');

  factory AuthException.sessionExpired() =>
      const AuthException('Your session has expired. Please sign in again.', code: 'session_expired');

  factory AuthException.notAuthenticated() =>
      const AuthException('You must be signed in to continue.', code: 'not_authenticated');
}
