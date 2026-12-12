import 'package:material_ui/material_ui.dart';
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
/// AppToast.error('Upload failed',
///     detail: ErrorFeedbackMapper.toastDetail(e));
/// AppToast.info('Coming soon');
/// AppToast.loading('Connecting...');
/// ```
class AppToast {
  AppToast._();

  static void success(String message, {String? detail}) => _show(
        title: message,
        detail: detail,
        icon: LucideIcons.circle_check,
        iconColor: AppTokens.successTint,
      );

  static void error(String message, {String? detail}) => _show(
        title: message,
        detail: detail,
        icon: LucideIcons.triangle_exclamation_point,
        iconColor: AppColorSchemes.dark.error,
      );

  /// [actionLabel] adds a button (e.g. Undo) that runs [onAction] and
  /// closes the toast; such toasts stay up a little longer.
  static void info(String message,
          {String? detail, String? actionLabel, VoidCallback? onAction}) =>
      _show(
        title: message,
        detail: detail,
        icon: LucideIcons.info,
        iconColor: null,
        actionLabel: actionLabel,
        onAction: onAction,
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
    required Color? iconColor,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final ctx = Zap.context;
    if (ctx == null) return;
    if (Zap.testMode) {
      return;
    }
    if (Zap.isSnackbarOpen) Zap.closeCurrentSnackbar();

    // Inverted surface: near-black ink in light mode, raised neutral in dark.
    final isDark = Zap.isDarkMode;
    final scheme = Zap.theme.colorScheme;
    final bg = isDark ? scheme.surfaceContainerHigh : scheme.onSurface;
    final fg = isDark ? scheme.onSurface : scheme.surface;
    final border = isDark ? scheme.outline : Colors.transparent;
    final hasAction = actionLabel != null && onAction != null;

    Zap.rawSnackbar(
      snackStyle: SnackStyle.floating,
      snackPosition: SnackPosition.bottom,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 28),
      borderRadius: 16,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      backgroundColor: bg,
      borderColor: border,
      borderWidth: 1,
      duration: Duration(seconds: hasAction ? 5 : 3),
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
      messageText: _ToastMessage(
        title: title,
        detail: detail,
        icon: icon,
        iconColor: iconColor,
        fg: fg,
        actionLabel: actionLabel,
        onAction: onAction,
      ),
    );
  }
}

class _ToastMessage extends StatelessWidget {
  const _ToastMessage({
    required this.title,
    required this.detail,
    required this.icon,
    required this.iconColor,
    required this.fg,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String? detail;
  final IconData icon;
  final Color? iconColor;
  final Color fg;
  final String? actionLabel;
  final void Function()? onAction;

  @override
  Widget build(BuildContext context) {
    final detail = this.detail;
    final actionLabel = this.actionLabel;
    final onAction = this.onAction;
    final hasDetail = detail != null && detail.isNotEmpty;
    final hasAction = actionLabel != null && onAction != null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ExcludeSemantics(child: Icon(icon, color: iconColor ?? fg, size: 20)),
        const SizedBox(width: AppTokens.space12),
        Expanded(
          // Live region: screen readers announce the toast when it appears.
          child: Semantics(
            container: true,
            liveRegion: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: AppTokens.fontFamily,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: fg,
                    height: 1.5,
                  ),
                ),
                if (hasDetail) ...[
                  const SizedBox(height: AppTokens.space4),
                  Text(
                    detail,
                    style: TextStyle(
                      fontFamily: AppTokens.fontFamily,
                      fontSize: 12,
                      color: fg.withValues(alpha: 0.78),
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (hasAction)
          TextButton(
            onPressed: () {
              if (Zap.isSnackbarOpen) Zap.closeCurrentSnackbar();
              onAction();
            },
            style: TextButton.styleFrom(foregroundColor: fg),
            child: Text(actionLabel,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
      ],
    );
  }
}
