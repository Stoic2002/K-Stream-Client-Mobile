/// App-wide constants
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'K-Stream';
  static const String appVersion = '1.0.0';

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String themeKey = 'theme_mode';

  // Animation Durations
  static const Duration shortDuration = Duration(milliseconds: 200);
  static const Duration normalDuration = Duration(milliseconds: 300);
  static const Duration longDuration = Duration(milliseconds: 500);

  // Snackbar Durations
  static const Duration snackbarSuccess = Duration(seconds: 3);
  static const Duration snackbarError = Duration(seconds: 4);
  static const Duration snackbarInfo = Duration(seconds: 3);
  static const Duration snackbarWarning = Duration(seconds: 4);

  // UI
  static const double borderRadius = 12.0;
  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusLarge = 16.0;
  static const double spacing = 16.0;
  static const double spacingSmall = 8.0;
  static const double spacingLarge = 24.0;
}
