import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/zap_tokens.dart';

enum ZapSnackbarType { success, error, info, warning }

class ZapSnackbar {
  static void show(
    BuildContext context,
    String message, {
    ZapSnackbarType type = ZapSnackbarType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    Color bg;
    IconData icon;

    switch (type) {
      case ZapSnackbarType.success:
        bg = ZapTokens.signalGreen;
        icon = LucideIcons.circle_check;
        break;
      case ZapSnackbarType.error:
        bg = ZapTokens.signalRose;
        icon = LucideIcons.triangle_alert;
        break;
      case ZapSnackbarType.warning:
        bg = ZapTokens.signalAmber;
        icon = LucideIcons.circle_alert;
        break;
      case ZapSnackbarType.info:
        bg = ZapTokens.signalBlue;
        icon = LucideIcons.info;
        break;
    }

    final snackBar = SnackBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      duration: duration,
      margin: const EdgeInsets.all(ZapTokens.space16),
      content: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: ZapTokens.space16,
          vertical: ZapTokens.space12,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(ZapTokens.radiusMd),
          boxShadow: ZapTokens.glow(bg, 18),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: ZapTokens.space16),
            Expanded(
              child: Text(
                message,
                style: ZapTokens.bodyMd.copyWith(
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

class ZapSnackBar {
  const ZapSnackBar._();

  static void showSuccess(BuildContext context, String message) {
    ZapSnackbar.show(context, message, type: ZapSnackbarType.success);
  }

  static void showError(BuildContext context, String message) {
    ZapSnackbar.show(context, message, type: ZapSnackbarType.error);
  }

  static void showInfo(BuildContext context, String message) {
    ZapSnackbar.show(context, message, type: ZapSnackbarType.info);
  }
}
