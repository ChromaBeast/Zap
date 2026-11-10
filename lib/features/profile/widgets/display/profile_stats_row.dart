import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_card.dart';

class ProfileStatsRow extends StatelessWidget {
  final int filesShared;
  final int friendCount;
  final int deviceCount;

  const ProfileStatsRow({
    super.key,
    required this.filesShared,
    required this.friendCount,
    required this.deviceCount,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.space16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Expanded(
            child: _ProfileStat(
              value: '$filesShared',
              label: AppCopy.text('ui58fd874f'),
            ),
          ),
          Container(
            width: 1,
            height: 40,
            color: AppTokens.subtleBorderFor(context),
          ),
          Expanded(
            child: _ProfileStat(
              value: '$friendCount',
              label: AppCopy.text('ui63cc7b7a'),
            ),
          ),
          Container(
            width: 1,
            height: 40,
            color: AppTokens.subtleBorderFor(context),
          ),
          Expanded(
            child: _ProfileStat(
              value: '$deviceCount',
              label: AppCopy.text('ui27acf320'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Stat cell: 22/700 ink value over an 11/600 muted label.
class _ProfileStat extends StatelessWidget {
  final String value;
  final String label;

  const _ProfileStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: AppTokens.displayMd.copyWith(
            color: AppTokens.textFor(context),
            fontFeatures: AppTokens.tabularNums,
          ),
        ),
        const SizedBox(height: AppTokens.space4),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTokens.label.copyWith(
            color: AppTokens.mutedTextFor(context),
          ),
        ),
      ],
    );
  }
}
