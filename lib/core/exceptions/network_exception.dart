import 'app_exception.dart';

class NetworkException extends AppException {
  final int? statusCode;

  const NetworkException(super.message, {super.code, this.statusCode});

  factory NetworkException.noConnection() =>
      const NetworkException('No internet connection.', code: 'no_connection');

  factory NetworkException.timeout() =>
      const NetworkException('Request timed out. Please try again.', code: 'timeout');

  factory NetworkException.serverError([int? statusCode]) => NetworkException(
        'Server error. Please try again later.',
        code: 'server_error',
        statusCode: statusCode,
      );

  factory NetworkException.unauthorized() =>
      const NetworkException('Unauthorized. Please sign in again.', code: 'unauthorized', );
}
