import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/profile/models/setup_item.dart';

class ChecklistCompletedTile extends StatelessWidget {
  final SetupItem item;

  const ChecklistCompletedTile({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    final bg = isDark
        ? AppTokens.surfaceDark.withValues(alpha: 0.7)
        : AppTokens.raised;
    final subtitleText = item.completedSubtitle ?? item.subtitle;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space16 + 2,
        vertical: AppTokens.space16,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTokens.r18),
        border: Border.all(
          color: AppTokens.borderFor(context).withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: isDark ? AppTokens.inkPrimaryDk : AppTokens.inkPrimary,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.check_rounded,
              size: 14,
              color: isDark ? AppTokens.inkPrimary : AppTokens.inkPrimaryDk,
            ),
          ),
          const SizedBox(width: AppTokens.space12 + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.title,
                  style: AppTokens.titleMd.copyWith(
                    color: AppTokens.textFor(context),
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                if (subtitleText.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitleText,
                    style: AppTokens.bodyMd.copyWith(
                      color: AppTokens.mutedTextFor(context),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppTokens.space12),
          Text(
            'Done',
            style: AppTokens.label.copyWith(
              color: isDark ? AppTokens.signalGreen : AppTokens.successStrong,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
