import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_progress_ring.dart';

class ChecklistProgressBanner extends StatelessWidget {
  final double completion;
  final int completeCount;
  final int totalCount;

  const ChecklistProgressBanner({
    super.key,
    required this.completion,
    required this.completeCount,
    required this.totalCount,
  });

  String _progressTitle() {
    if (completion >= 1.0) {
      return 'All systems active!';
    } else if (completion >= 0.5) {
      return 'More than halfway there!';
    } else if (completion > 0.0) {
      return 'Great start! Keep going.';
    } else {
      return "Let's get you set up!";
    }
  }

  @override
  Widget build(BuildContext context) {
    final percent = (completion * 100).round();
    final ringColor =
        completion >= 1.0 ? AppTokens.signalGreen : AppTokens.signalBlue;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space20,
        vertical: AppTokens.space20,
      ),
      decoration: BoxDecoration(
        color: AppTokens.surfaceDark,
        borderRadius: BorderRadius.circular(AppTokens.r20),
        border: Border.all(
          color: AppTokens.border.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              _progressTitle(),
              style: AppTokens.titleMd.copyWith(
                color: AppTokens.inkPrimaryDk,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.2,
              ),
            ),
          ),
          const SizedBox(width: AppTokens.space16),
          SizedBox(
            width: 52,
            height: 52,
            child: AppProgressRing(
              value: completion,
              size: 52,
              strokeWidth: 4.5,
              color: ringColor,
              backgroundColor: AppTokens.raisedDark,
              child: Text(
                '$percent%',
                style: AppTokens.label.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: AppTokens.inkPrimaryDk,
                  fontFeatures: AppTokens.tabularNums,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
