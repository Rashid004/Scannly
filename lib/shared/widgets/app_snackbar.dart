import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

enum SnackbarType { success, error, info, warning }

class AppSnackbar {
  AppSnackbar._();

  static void show(
    BuildContext context,
    String message, {
    SnackbarType type = SnackbarType.info,
    Duration duration = const Duration(seconds: 3),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final colorMap = {
      SnackbarType.success: AppColors.success,
      SnackbarType.error: AppColors.error,
      SnackbarType.info: AppColors.info,
      SnackbarType.warning: AppColors.warning,
    };

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: colorMap[type],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.all(16),
          duration: duration,
          action: actionLabel != null
              ? SnackBarAction(
                  label: actionLabel,
                  textColor: Colors.white,
                  onPressed: onAction ?? () {},
                )
              : null,
        ),
      );
  }

  static void success(BuildContext context, String message) =>
      show(context, message, type: SnackbarType.success);

  static void error(BuildContext context, String message) =>
      show(context, message, type: SnackbarType.error, duration: const Duration(seconds: 5));

  static void info(BuildContext context, String message) =>
      show(context, message, type: SnackbarType.info);
}
