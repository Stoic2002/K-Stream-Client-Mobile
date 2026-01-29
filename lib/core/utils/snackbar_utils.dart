import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../constants/app_constants.dart';

/// Snackbar types for different feedback
enum SnackbarType { success, error, info, warning }

/// Utility class for showing snackbars throughout the app
class SnackbarUtils {
  SnackbarUtils._();

  /// Show a snackbar with the specified type
  static void show(
    BuildContext context, {
    required String message,
    required SnackbarType type,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final snackBar = SnackBar(
      content: Row(
        children: [
          Icon(_getIcon(type), color: Colors.white, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
        ],
      ),
      backgroundColor: _getColor(type),
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      duration: _getDuration(type),
      action: actionLabel != null
          ? SnackBarAction(
              label: actionLabel,
              textColor: Colors.white,
              onPressed: onAction ?? () {},
            )
          : null,
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(snackBar);
  }

  /// Show success snackbar
  static void showSuccess(BuildContext context, String message) {
    show(context, message: message, type: SnackbarType.success);
  }

  /// Show error snackbar
  static void showError(BuildContext context, String message) {
    show(context, message: message, type: SnackbarType.error);
  }

  /// Show info snackbar
  static void showInfo(BuildContext context, String message) {
    show(context, message: message, type: SnackbarType.info);
  }

  /// Show warning snackbar
  static void showWarning(BuildContext context, String message) {
    show(context, message: message, type: SnackbarType.warning);
  }

  static Color _getColor(SnackbarType type) {
    switch (type) {
      case SnackbarType.success:
        return AppColors.success;
      case SnackbarType.error:
        return AppColors.error;
      case SnackbarType.info:
        return AppColors.info;
      case SnackbarType.warning:
        return AppColors.warning;
    }
  }

  static IconData _getIcon(SnackbarType type) {
    switch (type) {
      case SnackbarType.success:
        return Icons.check_circle_outline;
      case SnackbarType.error:
        return Icons.error_outline;
      case SnackbarType.info:
        return Icons.info_outline;
      case SnackbarType.warning:
        return Icons.warning_amber_outlined;
    }
  }

  static Duration _getDuration(SnackbarType type) {
    switch (type) {
      case SnackbarType.success:
        return AppConstants.snackbarSuccess;
      case SnackbarType.error:
        return AppConstants.snackbarError;
      case SnackbarType.info:
        return AppConstants.snackbarInfo;
      case SnackbarType.warning:
        return AppConstants.snackbarWarning;
    }
  }
}
