import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_app_bar.dart';
import 'package:zap/core/widgets/zap_empty_state.dart';
import 'package:zap/core/widgets/zap_scaffold.dart';
import 'package:zap/shared/database/database.dart';
import '../widgets/notification_tile.dart';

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
            icon: const Icon(LucideIcons.square_check),
            tooltip: 'Mark all as read',
            onPressed: () async {
              await notificationService.markAllAsRead();
            },
          ),
          IconButton(
            icon: const Icon(LucideIcons.trash_2),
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
                iconData: LucideIcons.bell_off,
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
              return NotificationTile(notice: notice);
            },
          );
        },
      ),
    );
  }
}
