import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Centered dialog heading with a success-tinted shield tile, used by the
/// nearby verification dialogs.
class VerificationDialogTitle extends StatelessWidget {
  const VerificationDialogTitle({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final success = AppTokens.successFor(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: success.withValues(alpha: 0.14),
            shape: BoxShape.circle,
          ),
          child: Icon(LucideIcons.shield_check, size: 26, color: success),
        ),
        const SizedBox(height: AppTokens.space16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTokens.titleLg.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppTokens.textFor(context),
          ),
        ),
      ],
    );
  }
}

/// Message plus the 6-digit code rendered as two 3-digit groups.
class VerificationCodeBody extends StatelessWidget {
  const VerificationCodeBody({
    super.key,
    required this.message,
    required this.code,
  });

  final String message;
  final String code;

  @override
  Widget build(BuildContext context) {
    final groups =
        code.length == 6 ? [code.substring(0, 3), code.substring(3)] : [code];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
          style: AppTokens.bodyMd.copyWith(
            color: AppTokens.mutedTextFor(context),
          ),
        ),
        const SizedBox(height: AppTokens.space20),
        Semantics(
          label: groups.join(' '),
          excludeSemantics: true,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < groups.length; i++) ...[
                if (i > 0) const SizedBox(width: AppTokens.space12),
                _CodeGroup(text: groups[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _CodeGroup extends StatelessWidget {
  const _CodeGroup({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space16,
        vertical: AppTokens.space12,
      ),
      decoration: BoxDecoration(
        color: AppTokens.cardFor(context),
        borderRadius: BorderRadius.circular(AppTokens.r16),
        border: Border.all(color: AppTokens.subtleBorderFor(context)),
      ),
      child: Text(
        text,
        style: AppTokens.displayMd.copyWith(
          fontSize: 32,
          fontWeight: FontWeight.w600,
          letterSpacing: 6,
          fontFeatures: AppTokens.tabularNums,
          color: AppTokens.textFor(context),
        ),
      ),
    );
  }
}
