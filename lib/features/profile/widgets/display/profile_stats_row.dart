import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_card.dart';
import 'package:zap/core/widgets/app_stat_card.dart';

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
            child: AppStatCard(
              value: '$filesShared',
              label: 'Transfers',
            ),
          ),
          Container(
            width: 1,
            height: 40,
            color: AppTokens.borderFor(context).withValues(alpha: 0.5),
          ),
          Expanded(
            child: AppStatCard(
              value: '$friendCount',
              label: 'Friends',
            ),
          ),
          Container(
            width: 1,
            height: 40,
            color: AppTokens.borderFor(context).withValues(alpha: 0.5),
          ),
          Expanded(
            child: AppStatCard(
              value: '$deviceCount',
              label: 'Devices',
            ),
          ),
        ],
      ),
    );
  }
}
