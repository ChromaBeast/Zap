import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_app_bar.dart';
import 'package:zap/core/widgets/app_empty_state.dart';
import 'package:zap/core/widgets/app_scaffold.dart';
import 'package:zap/shared/database/database.dart';
import '../widgets/notification_tile.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  late final Stream<List<SystemNoticesTableData>> _noticesStream;

  @override
  void initState() {
    super.initState();
    _noticesStream = ref.read(systemNoticeServiceProvider).watchNotices();
  }

  @override
  Widget build(BuildContext context) {
    final notificationService = ref.watch(systemNoticeServiceProvider);

    return AppScaffold(
      ambient: AmbientMode.none,
      padding: EdgeInsets.zero,
      appBar: AppAppBar(
        titleText: 'Notification center',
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
            icon: const Icon(LucideIcons.trash),
            tooltip: 'Clear all',
            onPressed: () async {
              await notificationService.clearAll();
            },
          ),
        ],
      ),
      body: StreamBuilder<List<SystemNoticesTableData>>(
        stream: _noticesStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final notices = snapshot.data ?? [];

          if (notices.isEmpty) {
            return const Center(
              child: AppEmptyState(
                iconData: LucideIcons.bell_off,
                headline: 'No notifications yet',
                subtext:
                    'Transfer updates and friend requests will appear here.',
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppTokens.space16),
            itemCount: notices.length,
            separatorBuilder: (_, __) =>
                const SizedBox(height: AppTokens.space8),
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
