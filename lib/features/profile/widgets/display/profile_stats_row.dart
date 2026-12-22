import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

/// Row of stat cards: tone icon, Display M value, muted caption.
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
    final dark = AppTokens.isDark(context);
    return Row(
      children: [
        Expanded(
          child: _ProfileStat(
            icon: LucideIcons.users,
            tone: dark ? AppTokens.signalPurple : AppTokens.friendStrong,
            value: '$friendCount',
            label: AppCopy.text('ui63cc7b7a'),
          ),
        ),
        const SizedBox(width: AppTokens.space12),
        Expanded(
          child: _ProfileStat(
            icon: LucideIcons.monitor,
            tone: dark ? AppTokens.tealSignal : AppTokens.nearbyStrong,
            value: '$deviceCount',
            label: AppCopy.text('ui27acf320'),
          ),
        ),
        const SizedBox(width: AppTokens.space12),
        Expanded(
          child: _ProfileStat(
            icon: LucideIcons.arrow_left_right,
            tone: AppTokens.accentFor(context),
            value: '$filesShared',
            label: AppCopy.text('ui58fd874f'),
          ),
        ),
      ],
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final IconData icon;
  final Color tone;
  final String value;
  final String label;

  const _ProfileStat({
    required this.icon,
    required this.tone,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTokens.space12 + 2),
      decoration: BoxDecoration(
        color: AppTokens.cardFor(context),
        borderRadius: BorderRadius.circular(AppTokens.r20),
        border: Border.all(color: AppTokens.subtleBorderFor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: tone),
          const SizedBox(height: AppTokens.space8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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
            style: AppTokens.bodyMd.copyWith(
              color: AppTokens.mutedTextFor(context),
            ),
          ),
        ],
      ),
    );
  }
}
