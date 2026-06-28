import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';

class SetupItem {
  final String title;
  final String subtitle;
  final bool complete;
  final IconData icon;
  final Color color;
  final Future<void> Function() action;

  const SetupItem({
    required this.title,
    required this.subtitle,
    required this.complete,
    required this.icon,
    required this.color,
    required this.action,
  });
}

class ProgressHero extends StatelessWidget {
  final double completion;
  final int completeCount;
  final int totalCount;

  const ProgressHero({
    super.key,
    required this.completion,
    required this.completeCount,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    final complete = completion == 1.0;
    final color = complete ? AppTokens.signalGreen : AppTokens.signalBlue;

    return SizedBox(
      height: 140,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (complete)
            Container(
              width: 124,
              height: 124,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.08),
                border: Border.all(
                  color: color.withValues(alpha: 0.16),
                  width: 1,
                ),
              ),
            ),
          SizedBox(
            width: 80,
            height: 80,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AppProgressRing(value: completion, size: 80, color: color),
                Text(
                  '${(completion * 100).round()}%',
                  style: AppTokens.displayMd.copyWith(
                    color: AppTokens.textFor(context),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: AppTokens.space12,
            child: Text(
              '$completeCount of $totalCount complete',
              style: AppTokens.bodyMd.copyWith(
                color: AppTokens.mutedTextFor(context).withValues(alpha: 0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ChecklistCard extends StatelessWidget {
  final SetupItem item;
  final bool active;

  const ChecklistCard({
    super.key,
    required this.item,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Widget card = AppGlassCard(
      blur: 20,
      opacity: isDark ? 0.45 : 0.65,
      child: Row(
        children: [
          SizedBox(
            width: 32,
            height: 32,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AppProgressRing(
                  value: item.complete ? 1.0 : 0.0,
                  size: 32,
                  color: item.complete
                      ? AppTokens.signalGreen
                      : AppTokens.signalBlue,
                ),
                Icon(
                  item.complete ? Icons.check_rounded : item.icon,
                  color: item.complete ? AppTokens.signalGreen : item.color,
                  size: 16,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: AppTokens.titleMd.copyWith(
                    color: AppTokens.textFor(context),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppTokens.space4),
                Text(
                  item.subtitle,
                  style: AppTokens.bodyMd.copyWith(
                    color: AppTokens.mutedTextFor(context).withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppTokens.space12),
          if (item.complete)
            const Icon(
              Icons.check_circle_rounded,
              color: AppTokens.signalGreen,
              size: 32,
            )
          else
            AppButton(
              label: 'Allow',
              size: AppButtonSize.sm,
              onTap: item.action,
            ),
        ],
      ),
    );

    if (active) {
      card = Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTokens.r16),
          border: Border.all(
            color: AppTokens.signalBlue.withValues(alpha: 0.3),
            width: 1.5,
          ),
        ),
        child: card,
      );
    }

    return Opacity(
      opacity: item.complete ? 0.5 : 1.0,
      child: card,
    );
  }
}
