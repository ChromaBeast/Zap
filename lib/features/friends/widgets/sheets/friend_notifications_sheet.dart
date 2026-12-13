import 'package:zap/l10n/app_copy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/app/providers/session_providers.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';

/// Per-friend notification rule, opened from the friend's menu. Each switch
/// starts at the user's own setting; changing one saves a rule for this
/// friend that wins over that setting.
class FriendNotificationsSheet extends ConsumerStatefulWidget {
  const FriendNotificationsSheet({super.key, required this.friend});

  final Friend friend;

  static Future<void> show(BuildContext context, Friend friend) {
    final name = friend.friendDisplayName.trim().isNotEmpty
        ? friend.friendDisplayName.trim()
        : friend.friendEmail;
    return AppBottomSheet.show<void>(
      context: context,
      title: AppCopy.text('uiFriendNotificationsTitle', [name]),
      child: FriendNotificationsSheet(friend: friend),
    );
  }

  @override
  ConsumerState<FriendNotificationsSheet> createState() =>
      _FriendNotificationsSheetState();
}

class _FriendNotificationsSheetState
    extends ConsumerState<FriendNotificationsSheet> {
  bool _busy = false;

  String get _friendId => widget.friend.friendUserId;

  Future<void> _save(Future<void> Function() write) async {
    setState(() => _busy = true);
    try {
      await write();
    } catch (e) {
      AppToast.error(
        AppCopy.text('uif66eef1d'),
        detail: ErrorFeedbackMapper.toastDetail(e),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifications = ref.watch(notificationServiceProvider);
    final defaults = notifications.notificationPreferences;
    final rule = notifications.friendOverride(_friendId);
    final request = rule?.requestAlertsEnabled ?? defaults.requestAlertsEnabled;
    final progress =
        rule?.progressAlertsEnabled ?? defaults.progressAlertsEnabled;
    final completion =
        rule?.completionAlertsEnabled ?? defaults.completionAlertsEnabled;

    void write({bool? r, bool? p, bool? c}) => _save(
          () => notifications.upsertFriendOverride(
            _friendId,
            NotificationPreferenceOverride(
              requestAlertsEnabled: r ?? request,
              progressAlertsEnabled: p ?? progress,
              completionAlertsEnabled: c ?? completion,
            ),
          ),
        );

    Widget toggle(String label, bool value, ValueChanged<bool> onChanged) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppTokens.space8),
          child: AppToggle(
            label: label,
            value: value,
            onChanged: _busy ? null : onChanged,
          ),
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppCopy.text('uiFriendNotificationsBody'),
          style: AppTokens.bodyMd.copyWith(
            color: AppTokens.mutedTextFor(context),
          ),
        ),
        const SizedBox(height: AppTokens.space12),
        toggle(AppCopy.text('uie1ff4a96'), request, (v) => write(r: v)),
        toggle(AppCopy.text('ui84605b6d'), progress, (v) => write(p: v)),
        toggle(AppCopy.text('ui970e09a8'), completion, (v) => write(c: v)),
        if (rule != null) ...[
          const SizedBox(height: AppTokens.space12),
          AppButton(
            label: AppCopy.text('uiFriendNotificationsReset'),
            variant: AppButtonVariant.secondary,
            onTap: _busy
                ? null
                : () => _save(
                      () => notifications.removeFriendOverride(_friendId),
                    ),
          ),
        ],
      ],
    );
  }
}
