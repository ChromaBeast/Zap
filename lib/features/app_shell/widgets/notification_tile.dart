import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/shared/widgets/common/home_icon_tile.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/state/zap.dart';

class NotificationTile extends ConsumerWidget {
  const NotificationTile({super.key, required this.notice});

  final SystemNoticesTableData notice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationService = ref.read(systemNoticeServiceProvider);

    final (icon, tone) = switch (notice.type) {
      'friend_request' => (LucideIcons.user_plus, HomeTone.purple),
      'transfer_failed' => (LucideIcons.circle_exclamation_point, HomeTone.danger),
      'transfer_completed' => (LucideIcons.download, HomeTone.green),
      _ => (LucideIcons.info, HomeTone.neutral),
    };
    final unread = !notice.isRead;
    final radius = BorderRadius.circular(AppTokens.r20);

    return Material(
      color: unread ? AppTokens.cardFor(context) : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: unread
            ? BorderSide(color: AppTokens.subtleBorderFor(context))
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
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
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: HomeToneColors.tint(context, tone),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon,
                    size: 20, color: HomeToneColors.foreground(context, tone)),
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            notice.title,
                            style: AppTokens.titleMd.copyWith(
                              color: AppTokens.textFor(context),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppTokens.space8),
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            _formatTime(notice.timestamp),
                            style: TextStyle(
                              fontFamily: AppTokens.fontFamily,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppTokens.tertiaryTextFor(context),
                            ),
                          ),
                        ),
                        if (unread) ...[
                          const SizedBox(width: AppTokens.space8),
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(top: 2),
                            decoration: const BoxDecoration(
                                color: AppTokens.signalBlue,
                                shape: BoxShape.circle),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      notice.message,
                      style: AppTokens.bodyMd.copyWith(
                        color: AppTokens.mutedTextFor(context),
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
