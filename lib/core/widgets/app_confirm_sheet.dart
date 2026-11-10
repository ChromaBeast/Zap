import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_bottom_sheet.dart';
import 'package:zap/core/widgets/app_button.dart';

class AppConfirmSheet extends StatelessWidget {
  final String title;
  final String body;
  final String confirmLabel;
  final bool destructive;
  final VoidCallback onConfirm;

  const AppConfirmSheet({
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
    return AppBottomSheet.show<T>(
      context: context,
      title: title,
      child: AppConfirmSheet(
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
    final signal = destructive
        ? AppTokens.dangerFor(context)
        : AppTokens.accentFor(context);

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
              borderRadius: BorderRadius.circular(AppTokens.r16),
            ),
            child: Icon(
              destructive ? LucideIcons.triangle_alert : LucideIcons.info,
              color: signal,
              size: 26,
            ),
          ),
        ),
        const SizedBox(height: AppTokens.space16),
        Text(
          body,
          textAlign: TextAlign.center,
          style: AppTokens.body.copyWith(
            color: AppTokens.mutedTextFor(context),
            height: 1.5,
          ),
        ),
        const SizedBox(height: AppTokens.space24),
        AppButton(
          label: confirmLabel,
          variant: destructive
              ? AppButtonVariant.destructive
              : AppButtonVariant.primary,
          fullWidth: true,
          onTap: () {
            Navigator.of(context).pop();
            onConfirm();
          },
        ),
        const SizedBox(height: AppTokens.space8),
        AppButton(
          label: AppCopy.text('ui35afca3b'),
          variant: AppButtonVariant.secondary,
          fullWidth: true,
          onTap: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
