import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/theme/app_theme.dart';

/// Centralised toast / snackbar helper.
///
/// Usage:
/// ```dart
/// AppToast.success('File sent!');
/// AppToast.error('Upload failed', detail: e.toString());
/// AppToast.info('Coming soon');
/// AppToast.loading('Connecting…');
/// ```
class AppToast {
  AppToast._();

  // ── Variants ─────────────────────────────────────────────────────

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

  // ── Core ─────────────────────────────────────────────────────────

  static void _show({
    required String title,
    String? detail,
    required IconData icon,
    required Color iconColor,
  }) {
    // Dismiss any existing snackbar so toasts don't stack.
    if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();

    final isDark = Get.isDarkMode;
    final bg = isDark ? const Color(0xFF1E1E2E) : Colors.white;
    final fg = isDark ? Colors.white : const Color(0xFF1A1A2E);

    Get.snackbar(
      title,
      detail ?? '',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      borderRadius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      backgroundColor: bg,
      colorText: fg,
      duration: const Duration(seconds: 3),
      animationDuration: const Duration(milliseconds: 280),
      boxShadows: [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.12),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ],
      icon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      shouldIconPulse: false,
      isDismissible: true,
      forwardAnimationCurve: Curves.easeOutCubic,
      reverseAnimationCurve: Curves.easeInCubic,
      messageText: detail != null && detail.isNotEmpty
          ? Text(detail,
              style: TextStyle(
                  fontSize: 13,
                  color: fg.withValues(alpha: 0.7),
                  height: 1.4))
          : const SizedBox.shrink(),
    );
  }
}
