import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/shared/database/database.dart';
import '../widgets/notification_tile.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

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
        titleText: AppCopy.text('uid3c61db7'),
        showDivider: true,
        blur: true,
        actions: [
          AppIconButton(
            icon: LucideIcons.square_check,
            tooltip: AppCopy.text('ui6d267c97'),
            onTap: () async {
              await notificationService.markAllAsRead();
            },
          ),
          AppIconButton(
            icon: LucideIcons.trash,
            tooltip: AppCopy.text('ui797a9445'),
            onTap: () async {
              await notificationService.clearAll();
            },
          ),
        ],
      ),
      body: ResponsiveContent(
          maxWidth: 840,
          padding: EdgeInsets.zero,
          child: StreamBuilder<List<SystemNoticesTableData>>(
            stream: _noticesStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: AppProgressIndicator());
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
          )),
    );
  }
}
