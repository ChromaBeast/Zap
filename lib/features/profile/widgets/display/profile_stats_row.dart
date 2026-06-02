import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/core/widgets/zap_stat_card.dart';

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
    return ZapCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Expanded(
            child: ZapStatCard(
              value: '$filesShared',
              label: 'Transfers',
            ),
          ),
          Container(
            width: 1,
            height: 40,
            color: Theme.of(context).dividerColor.withValues(alpha: 0.5),
          ),
          Expanded(
            child: ZapStatCard(
              value: '$friendCount',
              label: 'Friends',
            ),
          ),
          Container(
            width: 1,
            height: 40,
            color: Theme.of(context).dividerColor.withValues(alpha: 0.5),
          ),
          Expanded(
            child: ZapStatCard(
              value: '$deviceCount',
              label: 'Devices',
            ),
          ),
        ],
      ),
    );
  }
}
