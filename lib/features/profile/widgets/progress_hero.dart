import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';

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
    final baseColor = complete ? AppTokens.signalGreen : AppTokens.signalBlue;

    return Padding(
      padding: const EdgeInsets.all(AppTokens.space16),
      child: AppCard(
        elevated: true,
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
                  strokeWidth: 5.5,
                  color: baseColor,
                  child: Text(
                    '${(completion * 100).round()}%',
                    style: AppTokens.titleLg.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppTokens.textFor(context),
                      letterSpacing: -0.5,
                      fontFeatures: AppTokens.tabularNums,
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
                      complete
                          ? AppCopy.text('ui7ca39490')
                          : AppCopy.text('ui77006e3e'),
                      style: AppTokens.titleLg.copyWith(
                        color: AppTokens.textFor(context),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppTokens.space4),
                    Text(
                      complete
                          ? AppCopy.text('ui884edc85')
                          : AppCopy.text('ui72bb6e29'),
                      style: AppTokens.bodyMd.copyWith(
                        color: AppTokens.mutedTextFor(context),
                      ),
                    ),
                    const SizedBox(height: AppTokens.space8),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: baseColor,
                          ),
                        ),
                        const SizedBox(width: AppTokens.space8),
                        Text(
                          AppCopy.text('ui917dae9', [
                            (completeCount).toString(),
                            (totalCount).toString()
                          ]),
                          style: AppTokens.label.copyWith(
                            color: baseColor,
                            fontWeight: FontWeight.w700,
                            fontFeatures: AppTokens.tabularNums,
                          ),
                        ),
                      ],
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
