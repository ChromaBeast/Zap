import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_bottom_sheet.dart';
import 'package:zap/core/widgets/zap_button.dart';

class ZapConfirmSheet extends StatelessWidget {
  final String title;
  final String body;
  final String confirmLabel;
  final bool destructive;
  final VoidCallback onConfirm;

  const ZapConfirmSheet({
    super.key,
    required this.title,
    required this.body,
    required this.confirmLabel,
    required this.onConfirm,
    this.destructive = false,
  });

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required String body,
    required String confirmLabel,
    required VoidCallback onConfirm,
    bool destructive = false,
  }) {
    return ZapBottomSheet.show<T>(
      context: context,
      title: title,
      child: ZapConfirmSheet(
        title: title,
        body: body,
        confirmLabel: confirmLabel,
        onConfirm: onConfirm,
        destructive: destructive,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final signal = destructive ? ZapTokens.signalRose : Theme.of(context).colorScheme.primary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: signal.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              boxShadow: ZapTokens.glow(signal, 24),
            ),
            child: Icon(
              destructive ? LucideIcons.triangle_alert : LucideIcons.info,
              color: signal,
            ),
          ),
        ),
        const SizedBox(height: ZapTokens.space16),
        Text(
          body,
          textAlign: TextAlign.center,
          style:
              ZapTokens.body.copyWith(color: ZapTokens.mutedTextFor(context)),
        ),
        const SizedBox(height: ZapTokens.space24),
        ZapButton(
          label: confirmLabel,
          variant: destructive
              ? ZapButtonVariant.destructive
              : ZapButtonVariant.primary,
          fullWidth: true,
          onTap: () {
            Navigator.of(context).pop();
            onConfirm();
          },
        ),
        const SizedBox(height: ZapTokens.space8),
        ZapButton(
          label: 'Cancel',
          variant: ZapButtonVariant.ghost,
          fullWidth: true,
          onTap: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
