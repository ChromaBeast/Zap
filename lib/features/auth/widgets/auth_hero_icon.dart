import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// 64px tinted circle with a 30px icon, shown above an auth screen title.
class AuthHeroIcon extends StatelessWidget {
  const AuthHeroIcon(
      {super.key, required this.icon, this.tone, this.size = 64});

  final IconData icon;

  /// Icon colour; the background is a 12% tint of it. Defaults to the accent.
  final Color? tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = tone ?? AppTokens.accentFor(context);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: size * 30 / 64, color: color),
      ),
    );
  }
}
