import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'app_card.dart';

class AppStatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData? icon;
  final Color? color;

  const AppStatCard({
    super.key,
    required this.value,
    required this.label,
    this.icon,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? AppTokens.signalBlue;
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, color: activeColor, size: 24),
          const SizedBox(height: AppTokens.space8),
        ],
        Text(
          value,
          style: AppTokens.displayLg.copyWith(
            color: activeColor,
          ),
        ),
        const SizedBox(height: AppTokens.space4),
        Text(
          label.toUpperCase(),
          style: AppTokens.label.copyWith(
            color: AppTokens.mutedTextFor(context),
          ),
        ),
      ],
    );

    if (color == null) return column;

    return AppCard(
      glow: color,
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space12,
        vertical: AppTokens.space16,
      ),
      child: column,
    );
  }
}


