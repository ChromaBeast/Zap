import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_card.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/state/app_runtime.dart';

class NotificationTile extends ConsumerWidget {
  const NotificationTile({super.key, required this.notice});

  final SystemNoticesTableData notice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationService = ref.read(systemNoticeServiceProvider);

    IconData getIcon() {
      switch (notice.type) {
        case 'friend_request':
          return LucideIcons.user_check;
        case 'transfer_failed':
          return LucideIcons.circle_alert;
        case 'transfer_completed':
          return LucideIcons.circle_check;
        default:
          return LucideIcons.info;
      }
    }

    Color getIconColor(BuildContext context) {
      switch (notice.type) {
        case 'friend_request':
          return Theme.of(context).colorScheme.primary;
        case 'transfer_failed':
          return AppTokens.signalRose;
        case 'transfer_completed':
          return AppTokens.signalGreen;
        default:
          return AppTokens.mutedTextFor(context);
      }
    }

    final iconColor = getIconColor(context);
    final primaryColor = Theme.of(context).colorScheme.primary;

    return AppCard(
      color: notice.isRead
          ? AppTokens.cardFor(context).withValues(alpha: 0.72)
          : AppTokens.cardFor(context),
      borderColor: notice.isRead
          ? AppTokens.borderFor(context).withValues(alpha: 0.45)
          : primaryColor.withValues(alpha: 0.22),
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        onTap: () async {
          await notificationService.markAsRead(notice.id);

          // Route handling
          if (notice.type == 'friend_request') {
            Zap.toNamed(AppRoutes.navigation);
          } else if (notice.type.startsWith('transfer_')) {
            Zap.toNamed(AppRoutes.history);
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.space16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(AppTokens.space8),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                  boxShadow:
                      notice.isRead ? null : AppTokens.glow(iconColor, 14),
                ),
                child: Icon(
                  getIcon(),
                  color: iconColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppTokens.space16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            notice.title,
                            style: AppTokens.titleMd.copyWith(
                              color: AppTokens.textFor(context),
                              fontWeight: notice.isRead
                                  ? FontWeight.w500
                                  : FontWeight.w700,
                            ),
                          ),
                        ),
                        if (!notice.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                                color: primaryColor,
                                shape: BoxShape.circle),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppTokens.space4),
                    Text(
                      notice.message,
                      style: AppTokens.bodyMd.copyWith(
                        color: AppTokens.mutedTextFor(context),
                      ),
                    ),
                    const SizedBox(height: AppTokens.space8),
                    Text(
                      _formatTime(notice.timestamp),
                      style: AppTokens.label.copyWith(
                        color: AppTokens.tertiaryTextFor(context),
                      ),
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

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
