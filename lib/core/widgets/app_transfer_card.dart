import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_pressable.dart';

class AppTransferCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String name;
  final String meta;
  final bool isOngoing;
  final double? progress;
  final String badge;
  final VoidCallback? onTap;
  final String? semanticLabel;

  const AppTransferCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.name,
    required this.meta,
    required this.isOngoing,
    this.progress,
    required this.badge,
    this.onTap,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      margin: const EdgeInsets.only(bottom: AppTokens.space12),
      padding: const EdgeInsets.all(AppTokens.space16),
      decoration: BoxDecoration(
        color: AppTokens.cardFor(context),
        borderRadius: BorderRadius.circular(AppTokens.r20),
        border: Border.all(color: AppTokens.subtleBorderFor(context)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(AppTokens.r12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: _TransferCardDetails(
              name: name,
              isOngoing: isOngoing,
              badge: badge,
              meta: meta,
              progress: progress,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return card;

    return Semantics(
      button: true,
      label: semanticLabel ?? name,
      child: AppPressable(
        onTap: onTap,
        builder: (context,
            {required hovered, required pressed, required focused}) {
          return AnimatedScale(
            scale: pressed ? 0.97 : 1,
            duration: AppMotion.quick,
            curve: AppMotion.spring,
            child: card,
          );
        },
      ),
    );
  }
}

class _TransferCardBadge extends StatelessWidget {
  const _TransferCardBadge({
    required this.isOngoing,
    required this.badge,
  });

  final bool isOngoing;
  final String badge;

  @override
  Widget build(BuildContext context) {
    final badgeFg = isOngoing
        ? AppTokens.accentFor(context)
        : AppTokens.successFor(context);
    final badgeBg =
        badgeFg.withValues(alpha: AppTokens.isDark(context) ? 0.18 : 0.12);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: badgeBg,
        borderRadius: BorderRadius.circular(AppTokens.rFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: badgeFg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            badge,
            style: TextStyle(
              fontFamily: AppTokens.fontFamily,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: badgeFg,
            ),
          ),
        ],
      ),
    );
  }
}

class _TransferCardDetails extends StatelessWidget {
  const _TransferCardDetails({
    required this.name,
    required this.isOngoing,
    required this.badge,
    required this.meta,
    required this.progress,
  });

  final String name;
  final bool isOngoing;
  final String badge;
  final String meta;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                name,
                style: AppTokens.titleMd.copyWith(
                  color: AppTokens.textFor(context),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppTokens.space8),
            _TransferCardBadge(
              isOngoing: isOngoing,
              badge: badge,
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          meta,
          style: AppTokens.bodyMd.copyWith(
            color: AppTokens.mutedTextFor(context),
          ),
        ),
        if (isOngoing && progress != null) ...[
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTokens.rFull),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: AppTokens.elevatedFor(context),
              valueColor: AlwaysStoppedAnimation<Color>(
                AppTokens.signalBlue,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
