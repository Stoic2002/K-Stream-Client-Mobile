/// Base exception class
class AppException implements Exception {
  final String message;
  final int? statusCode;

  AppException({required this.message, this.statusCode});

  @override
  String toString() => 'AppException: $message (code: $statusCode)';
}

/// Server exception (API errors)
class ServerException extends AppException {
  ServerException({required super.message, super.statusCode});
}

/// Network exception (no internet, timeout)
class NetworkException extends AppException {
  NetworkException({
    super.message = 'No internet connection',
    super.statusCode,
  });
}

/// Cache exception (local storage errors)
class CacheException extends AppException {
  CacheException({super.message = 'Cache error occurred', super.statusCode});
}

/// Authentication exception (401, token expired)
class AuthException extends AppException {
  AuthException({
    super.message = 'Authentication failed',
    super.statusCode = 401,
  });
}

/// Validation exception (input validation errors)
class ValidationException extends AppException {
  final Map<String, String>? fieldErrors;

  ValidationException({
    required super.message,
    super.statusCode = 400,
    this.fieldErrors,
  });
}

/// Not found exception (404)
class NotFoundException extends AppException {
  NotFoundException({
    super.message = 'Resource not found',
    super.statusCode = 404,
  });
}
