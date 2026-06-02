import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/theme/app_text_styles.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/state/app_runtime.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationService = ref.watch(systemNoticeServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Center'),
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
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    LucideIcons.bellOff,
                    size: 64,
                    color: Theme.of(context).hintColor.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'No notifications yet',
                    style: AppTextStyles.titleMedium.copyWith(
                      color: Theme.of(context).hintColor,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: notices.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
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
          return AppColors.primary;
        case 'transfer_failed':
          return AppColors.error;
        case 'transfer_completed':
          return AppColors.success;
        default:
          return Theme.of(context).hintColor;
      }
    }

    return Card(
      elevation: 0,
      color: notice.isRead
          ? Theme.of(context).cardColor.withValues(alpha: 0.6)
          : Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.radiusMd),
        side: BorderSide(
          color: notice.isRead
              ? Colors.transparent
              : AppColors.primary.withValues(alpha: 0.15),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.radiusMd),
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
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: getIconColor(context).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  getIcon(),
                  color: getIconColor(context),
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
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
                            style: AppTextStyles.titleMedium.copyWith(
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
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      notice.message,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      _formatTime(notice.timestamp),
                      style: AppTextStyles.labelSmall.copyWith(
                        color: Theme.of(context).hintColor.withValues(alpha: 0.7),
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
