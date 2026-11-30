import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/shared/database/database.dart';
import '../widgets/notification_actions_row.dart';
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
        blur: true,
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
                padding: const EdgeInsets.fromLTRB(AppTokens.space16,
                    AppTokens.space8, AppTokens.space16, AppTokens.space24),
                itemCount: notices.length + 1,
                separatorBuilder: (_, index) => SizedBox(
                    height: index == 0 ? AppTokens.space20 : AppTokens.space12),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return NotificationActionsRow(
                      onMarkAllRead: notificationService.markAllAsRead,
                      onClearAll: notificationService.clearAll,
                    );
                  }
                  return NotificationTile(notice: notices[index - 1]);
                },
              );
            },
          )),
    );
  }
}
