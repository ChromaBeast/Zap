import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_motion.dart';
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

    return Padding(
      padding: const EdgeInsets.all(AppTokens.space16),
      child: AppCard(
        elevated: true,
        glow: color,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppTokens.space8),
          child: Row(
            children: [
              SizedBox(
                width: 72,
                height: 72,
                child: AppProgressRing(
                  value: completion,
                  size: 72,
                  strokeWidth: 5,
                  color: color,
                  child: Text(
                    '${(completion * 100).round()}%',
                    style: AppTokens.titleLg.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTokens.textFor(context),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppTokens.space20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      complete ? 'All Systems Active' : 'System Configuration',
                      style: AppTokens.titleLg.copyWith(
                        color: AppTokens.textFor(context),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppTokens.space4),
                    Text(
                      complete
                          ? 'You are ready to send and receive files instantly.'
                          : 'Grant the required permissions below to enable nearby sharing.',
                      style: AppTokens.bodyMd.copyWith(
                        color: AppTokens.mutedTextFor(context),
                      ),
                    ),
                    const SizedBox(height: AppTokens.space8),
                    Text(
                      '$completeCount of $totalCount configured',
                      style: AppTokens.label.copyWith(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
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
    final isDark = AppTokens.isDark(context);
    
    final cardBg = item.complete
        ? (isDark ? AppTokens.surfaceDark : AppTokens.surface).withValues(alpha: 0.5)
        : (isDark ? AppTokens.raisedDark : AppTokens.raised);
        
    final iconBg = item.complete
        ? AppTokens.signalGreen.withValues(alpha: 0.12)
        : item.color.withValues(alpha: 0.12);

    return AnimatedContainer(
      duration: AppTokens.quick,
      curve: AppMotion.ease,
      child: AppCard(
        color: cardBg,
        borderColor: active && !item.complete
            ? AppTokens.signalBlue.withValues(alpha: 0.4)
            : AppTokens.borderFor(context).withValues(alpha: 0.05),
        borderRadius: AppTokens.r16,
        elevated: active && !item.complete,
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
                boxShadow: [
                  if (active && !item.complete)
                    BoxShadow(
                      color: item.color.withValues(alpha: 0.2),
                      blurRadius: 8,
                    ),
                ],
              ),
              child: Icon(
                item.complete ? Icons.check_rounded : item.icon,
                color: item.complete ? AppTokens.signalGreen : item.color,
                size: 20,
              ),
            ),
            const SizedBox(width: AppTokens.space16),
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
                      color: AppTokens.mutedTextFor(context),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppTokens.space12),
            if (item.complete)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.space12, vertical: AppTokens.space4),
                decoration: BoxDecoration(
                  color: AppTokens.signalGreen.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppTokens.r12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_rounded, color: AppTokens.signalGreen, size: 14),
                    const SizedBox(width: AppTokens.space4),
                    Text(
                      'Ready',
                      style: AppTokens.label.copyWith(
                        color: AppTokens.signalGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              )
            else
              AppButton(
                label: 'Configure',
                size: AppButtonSize.sm,
                foregroundColor: item.color,
                backgroundColor: item.color.withValues(alpha: 0.1),
                onTap: item.action,
              ),
          ],
        ),
      ),
    );
  }
}
