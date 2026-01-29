/// Environment configuration for K-Stream client
///
/// Usage:
/// - Development: flutter run
/// - Production: flutter run --dart-define=API_BASE_URL=https://your-prod-url.com/api
class EnvConfig {
  EnvConfig._();

  /// Default API Base URL (development/staging)
  static const String _defaultBaseUrl =
      'https://tream-ackend-stoic20026772-f0lguf6u.apn.leapcell.dev/api';

  /// Get API Base URL from dart-define or use default
  /// Pass via: --dart-define=API_BASE_URL=https://your-api.com/api
  static String get baseUrl => const String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: _defaultBaseUrl,
  );

  /// Check if running in production mode
  static bool get isProduction => const bool.fromEnvironment('PRODUCTION');

  /// Request timeout in seconds
  static const int connectTimeout = 30;
  static const int receiveTimeout = 30;
}
