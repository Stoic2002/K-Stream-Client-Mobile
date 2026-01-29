import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';

void main() {
  // Global error handling for production
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    // TODO: Log to crash reporting service (Crashlytics/Sentry)
    if (kDebugMode) {
      debugPrint('FlutterError: ${details.exception}');
    }
  };

  // Ensure binding is initialized in same zone as runApp
  WidgetsFlutterBinding.ensureInitialized();

  PlatformDispatcher.instance.onError = (error, stack) {
    if (kDebugMode) {
      debugPrint('Uncaught error: $error');
      debugPrint('Stack trace: $stack');
    }
    return true;
  };

  runApp(const ProviderScope(child: App()));
}
