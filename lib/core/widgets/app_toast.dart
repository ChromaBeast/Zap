import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/state/zap.dart';

/// Centralised toast / snackbar helper. The single notification surface in
/// Zap: neutral card, status-coloured icon, optional detail line.
///
/// Usage:
/// ```dart
/// AppToast.success('File sent');
/// AppToast.error('Upload failed', detail: e.toString());
/// AppToast.info('Coming soon');
/// AppToast.loading('Connecting...');
/// ```
class AppToast {
  AppToast._();

  static void success(String message, {String? detail}) => _show(
        title: message,
        detail: detail,
        icon: LucideIcons.circle_check,
        iconColor: AppTokens.signalGreen,
      );

  static void error(String message, {String? detail}) => _show(
        title: message,
        detail: detail,
        icon: LucideIcons.triangle_alert,
        iconColor: AppTokens.signalRose,
      );

  static void info(String message, {String? detail}) => _show(
        title: message,
        detail: detail,
        icon: LucideIcons.info,
        iconColor: AppTokens.signalBlue,
      );

  static void loading(String message, {String? detail}) => _show(
        title: message,
        detail: detail,
        icon: LucideIcons.loader_circle,
        iconColor: AppTokens.signalBlue,
      );

  static void _show({
    required String title,
    String? detail,
    required IconData icon,
    required Color iconColor,
  }) {
    final ctx = Zap.context;
    if (ctx == null) return;
    if (Zap.testMode) {
      return;
    }
    if (Zap.isSnackbarOpen) Zap.closeCurrentSnackbar();

    final isDark = Zap.isDarkMode;
    final bg = isDark ? AppTokens.surfaceDark : AppTokens.surface;
    final fg = AppTokens.textFor(ctx);
    final border = AppTokens.borderFor(ctx);
    final hasDetail = detail != null && detail.isNotEmpty;

    Zap.rawSnackbar(
      snackStyle: SnackStyle.floating,
      snackPosition: SnackPosition.bottom,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 28),
      borderRadius: 12,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      backgroundColor: bg,
      borderColor: border,
      borderWidth: 1,
      duration: const Duration(seconds: 3),
      animationDuration: AppMotion.quick,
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
          const SizedBox(width: AppTokens.space12),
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
                  const SizedBox(height: AppTokens.space4),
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
