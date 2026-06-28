import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';

enum AppSnackbarType { success, error, info, warning }

class AppSnackbar {
  static void show(
    BuildContext context,
    String message, {
    AppSnackbarType type = AppSnackbarType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    Color bg;
    IconData icon;

    switch (type) {
      case AppSnackbarType.success:
        bg = AppTokens.signalGreen;
        icon = LucideIcons.circle_check;
        break;
      case AppSnackbarType.error:
        bg = AppTokens.signalRose;
        icon = LucideIcons.triangle_alert;
        break;
      case AppSnackbarType.warning:
        bg = AppTokens.signalAmber;
        icon = LucideIcons.circle_alert;
        break;
      case AppSnackbarType.info:
        bg = AppTokens.signalBlue;
        icon = LucideIcons.info;
        break;
    }

    final snackBar = SnackBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      duration: duration,
      margin: const EdgeInsets.all(AppTokens.space16),
      content: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space16,
          vertical: AppTokens.space12,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          boxShadow: AppTokens.glow(bg, 18),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: AppTokens.space16),
            Expanded(
              child: Text(
                message,
                style: AppTokens.bodyMd.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(snackBar);
  }
}

class AppSnackBar {
  const AppSnackBar._();

  static void showSuccess(BuildContext context, String message) {
    AppSnackbar.show(context, message, type: AppSnackbarType.success);
  }

  static void showError(BuildContext context, String message) {
    AppSnackbar.show(context, message, type: AppSnackbarType.error);
  }

  static void showInfo(BuildContext context, String message) {
    AppSnackbar.show(context, message, type: AppSnackbarType.info);
  }
}
