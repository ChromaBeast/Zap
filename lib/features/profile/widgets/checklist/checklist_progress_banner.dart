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
    final isComplete = completion >= 1.0;
    final ringColor = isComplete ? AppTokens.signalGreen : AppTokens.signalBlue;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space20,
        vertical: AppTokens.space16,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF181817),
        borderRadius: BorderRadius.circular(AppTokens.r20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _progressTitle(),
                  style: AppTokens.titleLg.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: AppTokens.space4),
                Text(
                  '$completeCount of $totalCount steps completed',
                  style: AppTokens.bodyMd.copyWith(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 12,
                    fontFeatures: AppTokens.tabularNums,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppTokens.space16),
          SizedBox(
            width: 54,
            height: 54,
            child: AppProgressRing(
              value: completion,
              size: 54,
              strokeWidth: 4.5,
              color: ringColor,
              backgroundColor: Colors.white.withValues(alpha: 0.12),
              child: Text(
                '$percent%',
                style: AppTokens.titleMd.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: Colors.white,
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
