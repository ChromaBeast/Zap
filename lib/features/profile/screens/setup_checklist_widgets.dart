import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';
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
    final color = complete ? ZapTokens.signalGreen : ZapTokens.signalBlue;

    return SizedBox(
      height: 140,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (complete)
            ZapRadarPulse(active: true, color: color, ringCount: 3, size: 124),
          SizedBox(
            width: 80,
            height: 80,
            child: Stack(
              alignment: Alignment.center,
              children: [
                ZapProgressRing(value: completion, size: 80, color: color),
                Text(
                  '${(completion * 100).round()}%',
                  style: ZapTokens.displayMd.copyWith(
                    color: ZapTokens.textFor(context),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: ZapTokens.space12,
            child: Text(
              '$completeCount of $totalCount complete',
              style: ZapTokens.bodyMd.copyWith(
                color: ZapTokens.mutedTextFor(context),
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
    return Opacity(
      opacity: item.complete ? 0.5 : 1.0,
      child: ZapCard(
        elevated: !item.complete,
        glow: active ? ZapTokens.signalBlue : null,
        child: Row(
          children: [
            SizedBox(
              width: 32,
              height: 32,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ZapProgressRing(
                    value: item.complete ? 1.0 : 0.0,
                    size: 32,
                    color: item.complete
                        ? ZapTokens.signalGreen
                        : ZapTokens.signalBlue,
                  ),
                  Icon(
                    item.complete ? Icons.check_rounded : item.icon,
                    color: item.complete ? ZapTokens.signalGreen : item.color,
                    size: 16,
                  ),
                ],
              ),
            ),
            const SizedBox(width: ZapTokens.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: ZapTokens.titleMd.copyWith(
                      color: ZapTokens.textFor(context),
                    ),
                  ),
                  const SizedBox(height: ZapTokens.space4),
                  Text(
                    item.subtitle,
                    style: ZapTokens.bodyMd.copyWith(
                      color: ZapTokens.mutedTextFor(context),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: ZapTokens.space12),
            if (item.complete)
              const Icon(
                Icons.check_circle_rounded,
                color: ZapTokens.signalGreen,
                size: 32,
              )
            else
              ZapButton(
                label: 'Allow',
                size: ZapButtonSize.sm,
                onTap: item.action,
              ),
          ],
        ),
      ),
    );
  }
}
