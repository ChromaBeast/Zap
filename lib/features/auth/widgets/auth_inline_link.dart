import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// One tappable text-link treatment shared across auth screens.
class AuthInlineLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color? color;
  final double fontSize;

  const AuthInlineLink({
    super.key,
    required this.label,
    required this.onTap,
    this.color,
    this.fontSize = 13,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTokens.r8),
        // 48dp minimum touch target around the short link text.
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.space4,
              vertical: AppTokens.space4,
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                label,
                style: AppTokens.bodyMd.copyWith(
                  color: color ?? AppTokens.accentFor(context),
                  fontWeight: FontWeight.w600,
                  fontSize: fontSize,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
