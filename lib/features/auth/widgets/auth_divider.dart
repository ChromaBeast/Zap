import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Clean "Or" divider with subtle hairline lines.
class AuthDivider extends StatelessWidget {
  final String label;

  const AuthDivider({
    super.key,
    this.label = 'Or',
  });

  @override
  Widget build(BuildContext context) {
    final dividerColor = AppTokens.borderFor(context).withValues(alpha: 0.15);

    return Row(
      children: [
        Expanded(
          child: Divider(
            color: dividerColor,
            thickness: 1,
            height: 1,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
          child: Text(
            label,
            style: AppTokens.label.copyWith(
              color: AppTokens.mutedTextFor(context),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Divider(
            color: dividerColor,
            thickness: 1,
            height: 1,
          ),
        ),
      ],
    );
  }
}
