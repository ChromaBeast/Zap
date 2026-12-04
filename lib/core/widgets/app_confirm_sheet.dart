import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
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
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: signal.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              destructive
                  ? LucideIcons.triangle_exclamation_point
                  : LucideIcons.info,
              color: signal,
              size: 22,
            ),
          ),
        ),
        const SizedBox(height: AppTokens.space16),
        Text(
          body,
          style: AppTokens.body.copyWith(
            color: AppTokens.mutedTextFor(context),
            height: 1.5,
          ),
        ),
        const SizedBox(height: AppTokens.space24),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: AppCopy.text('ui35afca3b'),
                variant: AppButtonVariant.secondary,
                fullWidth: true,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: AppTokens.space12),
            Expanded(
              child: AppButton(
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
            ),
          ],
        ),
      ],
    );
  }
}
