import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Hairline divider with a centred "or" between two auth actions.
class AuthOrDivider extends StatelessWidget {
  const AuthOrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final line = Expanded(
      child: Container(height: 1, color: AppTokens.subtleBorderFor(context)),
    );
    return Row(
      children: [
        line,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.space12),
          child: Text(
            'or',
            style: AppTokens.bodyMd.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppTokens.tertiaryTextFor(context),
            ),
          ),
        ),
        line,
      ],
    );
  }
}
