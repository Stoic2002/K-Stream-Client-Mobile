import 'package:flutter/material.dart';

/// BuildContext extensions for easier access to theme and navigation
extension ContextExtensions on BuildContext {
  // ==================== THEME ====================

  /// Get current theme
  ThemeData get theme => Theme.of(this);

  /// Get text theme
  TextTheme get textTheme => Theme.of(this).textTheme;

  /// Get color scheme
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  // ==================== MEDIA QUERY ====================

  /// Get screen size
  Size get screenSize => MediaQuery.sizeOf(this);

  /// Get screen width
  double get screenWidth => MediaQuery.sizeOf(this).width;

  /// Get screen height
  double get screenHeight => MediaQuery.sizeOf(this).height;

  /// Check if keyboard is visible
  bool get isKeyboardVisible => MediaQuery.viewInsetsOf(this).bottom > 0;

  /// Get safe area padding
  EdgeInsets get padding => MediaQuery.paddingOf(this);

  // ==================== NAVIGATION ====================

  /// Pop current screen
  void pop<T>([T? result]) => Navigator.of(this).pop(result);

  /// Check if we can pop
  bool get canPop => Navigator.of(this).canPop();
}
