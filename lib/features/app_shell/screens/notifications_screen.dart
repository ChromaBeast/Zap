import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_app_bar.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/core/widgets/zap_empty_state.dart';
import 'package:zap/core/widgets/zap_scaffold.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/state/app_runtime.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationService = ref.watch(systemNoticeServiceProvider);

    return ZapScaffold(
      ambient: AmbientMode.none,
      padding: EdgeInsets.zero,
      appBar: ZapAppBar(
        titleText: 'Notification Center',
        showDivider: true,
        blur: true,
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.checkSquare),
            tooltip: 'Mark all as read',
            onPressed: () async {
              await notificationService.markAllAsRead();
            },
          ),
          IconButton(
            icon: const Icon(LucideIcons.trash2),
            tooltip: 'Clear all',
            onPressed: () async {
              await notificationService.clearAll();
            },
          ),
        ],
      ),
      body: StreamBuilder<List<SystemNoticesTableData>>(
        stream: notificationService.watchNotices(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final notices = snapshot.data ?? [];

          if (notices.isEmpty) {
            return const Center(
              child: ZapEmptyState(
                iconData: LucideIcons.bellOff,
                headline: 'No notifications yet',
                subtext:
                    'Transfer updates and friend requests will appear here.',
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(ZapTokens.space16),
            itemCount: notices.length,
            separatorBuilder: (_, __) =>
                const SizedBox(height: ZapTokens.space8),
            itemBuilder: (context, index) {
              final notice = notices[index];
              return _NotificationTile(notice: notice);
            },
          );
        },
      ),
    );
  }
}

class _NotificationTile extends ConsumerWidget {
  const _NotificationTile({required this.notice});

  final SystemNoticesTableData notice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationService = ref.read(systemNoticeServiceProvider);

    IconData getIcon() {
      switch (notice.type) {
        case 'friend_request':
          return LucideIcons.userCheck;
        case 'transfer_failed':
          return LucideIcons.alertCircle;
        case 'transfer_completed':
          return LucideIcons.checkCircle2;
        default:
          return LucideIcons.info;
      }
    }

    Color getIconColor(BuildContext context) {
      switch (notice.type) {
        case 'friend_request':
          return ZapTokens.signalBlue;
        case 'transfer_failed':
          return ZapTokens.signalRose;
        case 'transfer_completed':
          return ZapTokens.signalGreen;
        default:
          return ZapTokens.mutedTextFor(context);
      }
    }

    final iconColor = getIconColor(context);

    return ZapCard(
      color: notice.isRead
          ? ZapTokens.cardFor(context).withValues(alpha: 0.72)
          : ZapTokens.cardFor(context),
      borderColor: notice.isRead
          ? ZapTokens.borderFor(context).withValues(alpha: 0.45)
          : ZapTokens.signalBlue.withValues(alpha: 0.22),
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(ZapTokens.radiusLg),
        onTap: () async {
          await notificationService.markAsRead(notice.id);

          // Route handling
          if (notice.type == 'friend_request') {
            // Navigate to unified Radar/Discovery screen
            // Tab index 1 represents 'People & Devices' in navigation shell,
            // we direct the user to the Requests tab of that screen.
            Zap.toNamed(AppRoutes.navigation);
          } else if (notice.type.startsWith('transfer_')) {
            Zap.toNamed(AppRoutes.history);
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(ZapTokens.space16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(ZapTokens.space8),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                  boxShadow:
                      notice.isRead ? null : ZapTokens.glow(iconColor, 14),
                ),
                child: Icon(
                  getIcon(),
                  color: iconColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: ZapTokens.space16),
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
                            style: ZapTokens.titleMd.copyWith(
                              color: ZapTokens.textFor(context),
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
                            decoration: const BoxDecoration(
                              color: ZapTokens.signalBlue,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: ZapTokens.space4),
                    Text(
                      notice.message,
                      style: ZapTokens.bodyMd.copyWith(
                        color: ZapTokens.mutedTextFor(context),
                      ),
                    ),
                    const SizedBox(height: ZapTokens.space8),
                    Text(
                      _formatTime(notice.timestamp),
                      style: ZapTokens.label.copyWith(
                        color: ZapTokens.tertiaryTextFor(context),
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
