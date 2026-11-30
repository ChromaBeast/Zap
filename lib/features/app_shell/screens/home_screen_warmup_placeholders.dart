import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';

class HomeWarmupSectionStack extends StatelessWidget {
  const HomeWarmupSectionStack({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeWarmupPlaceholderSection(
          title: AppCopy.text('uifbaf1b33'),
          subtitle: AppCopy.text('ui2bb86d40'),
          icon: Icons.devices_outlined,
        ),
        SizedBox(height: 12),
        HomeWarmupPlaceholderSection(
          title: AppCopy.text('ui4e570d50'),
          subtitle: AppCopy.text('ui327af582'),
          icon: Icons.group_outlined,
        ),
      ],
    );
  }
}

class HomeWarmupPlaceholderSection extends StatelessWidget {
  const HomeWarmupPlaceholderSection({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final surface = AppTokens.cardFor(context);
    final lineColor = theme.colorScheme.onSurface.withValues(alpha: 0.08);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(AppTokens.r20),
        border: Border.all(color: AppTokens.subtleBorderFor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTokens.accentFor(context).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppTokens.r12),
                ),
                child:
                    Icon(icon, color: AppTokens.accentFor(context), size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.62),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 10,
            width: double.infinity,
            decoration: BoxDecoration(
              color: lineColor,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 10),
          // Fraction of the pane, not the window: this skeleton renders inside
          // a constrained pane, so size from real parent constraints.
          LayoutBuilder(
            builder: (context, constraints) => Container(
              height: 10,
              width: constraints.maxWidth * 0.42,
              decoration: BoxDecoration(
                color: lineColor,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
