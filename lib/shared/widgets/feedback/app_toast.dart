import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/app/theme/app_theme.dart';

/// Centralised toast / snackbar helper.
///
/// Usage:
/// ```dart
/// AppToast.success('File sent!');
/// AppToast.error('Upload failed', detail: e.toString());
/// AppToast.info('Coming soon');
/// AppToast.loading('Connectingâ€¦');
/// ```
class AppToast {
  AppToast._();

  // â”€â”€ Variants â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  static void success(String message, {String? detail}) => _show(
        title: message,
        detail: detail,
        icon: Icons.check_circle_rounded,
        iconColor: const Color(0xFF4CAF50),
      );

  static void error(String message, {String? detail}) => _show(
        title: message,
        detail: detail,
        icon: Icons.error_rounded,
        iconColor: const Color(0xFFE53935),
      );

  static void info(String message, {String? detail}) => _show(
        title: message,
        detail: detail,
        icon: Icons.info_rounded,
        iconColor: AppTheme.primaryColor,
      );

  static void loading(String message, {String? detail}) => _show(
        title: message,
        detail: detail,
        icon: Icons.sync_rounded,
        iconColor: AppTheme.primaryColor,
      );

  // â”€â”€ Core â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  static void _show({
    required String title,
    String? detail,
    required IconData icon,
    required Color iconColor,
  }) {
    // Dismiss any existing snackbar so toasts don't stack.
    if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();

    final isDark = Get.isDarkMode;
    final bg = isDark ? const Color(0xFF171823) : const Color(0xFFFDFDFE);
    final fg = isDark ? const Color(0xFFF4F6FB) : const Color(0xFF1B1D2A);
    final border = isDark ? const Color(0xFF2A2C3A) : const Color(0xFFE6E8EF);

    final hasDetail = detail != null && detail.isNotEmpty;

    Get.rawSnackbar(
      snackStyle: SnackStyle.FLOATING,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 28),
      borderRadius: 12,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      backgroundColor: bg,
      borderColor: border,
      borderWidth: 1,
      duration: const Duration(seconds: 3),
      animationDuration: const Duration(milliseconds: 280),
      boxShadows: [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.12),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
      shouldIconPulse: false,
      isDismissible: true,
      forwardAnimationCurve: Curves.easeOutCubic,
      reverseAnimationCurve: Curves.easeInCubic,
      messageText: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: fg,
                    height: 1.2,
                    letterSpacing: 0.1,
                  ),
                ),
                if (hasDetail) ...[
                  const SizedBox(height: 4),
                  Text(
                    detail,
                    style: TextStyle(
                      fontSize: 13,
                      color: fg.withValues(alpha: 0.7),
                      height: 1.35,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
