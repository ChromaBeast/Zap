import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_bottom_sheet.dart';
import 'package:zap/core/widgets/app_button.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/widgets/sheets/friend_detail_actions.dart';
import 'package:zap/features/friends/widgets/sheets/friend_detail_stats.dart';
import 'package:zap/features/friends/widgets/sheets/friend_notifications_sheet.dart';
import 'package:zap/features/friends/widgets/tiles/friend_tile_components.dart';
import 'package:zap/shared/utils/capability_detector.dart';

/// Friend details: a bottom sheet on mobile (Figma "Friend details sheet")
/// and the right-hand pane of the desktop split ([pane] = true).
class FriendDetailSheet extends StatefulWidget {
  const FriendDetailSheet({
    super.key,
    required this.friend,
    required this.controller,
    this.pane = false,
  });

  final Friend friend;
  final FriendsFeatureState controller;
  final bool pane;

  static Future<void> show(
      BuildContext context, Friend friend, FriendsFeatureState controller) {
    return AppBottomSheet.show<void>(
      context: context,
      title: AppCopy.text('ui71322d9f'),
      child: FriendDetailSheet(friend: friend, controller: controller),
    );
  }

  @override
  State<FriendDetailSheet> createState() => _FriendDetailSheetState();
}

class _FriendDetailSheetState extends State<FriendDetailSheet> {
  Friend get _friend => widget.friend;

  void _closeSheet() {
    if (!widget.pane) Navigator.pop(context);
  }

  List<FriendDetailAction> _actions() {
    final isFavorite = _friend.isFavorite;
    return [
      FriendDetailAction(
        icon: isFavorite ? Icons.star_rounded : LucideIcons.circle_check,
        label: isFavorite
            ? AppCopy.text('ui95ed8147')
            : AppCopy.text('ui90dc84ec'),
        onTap: () => setState(() {
          widget.controller.toggleFavorite(_friend);
        }),
      ),
      if (CapabilityDetector.hasNotificationSupport())
        FriendDetailAction(
          icon: LucideIcons.bell,
          label: AppCopy.text('ui381d190f'),
          onTap: () => FriendNotificationsSheet.show(context, _friend),
        ),
      FriendDetailAction(
        icon: LucideIcons.user_minus,
        label: AppCopy.text('ui1b6055cb'),
        onTap: () async {
          _closeSheet();
          await widget.controller.removeFriend(_friend);
        },
      ),
      FriendDetailAction(
        icon: LucideIcons.x,
        label: AppCopy.text('ui690f1139'),
        destructive: true,
        onTap: () async {
          _closeSheet();
          await widget.controller.blockFriend(_friend);
        },
      ),
    ];
  }

  Widget _shareButton() => AppButton(
        label: AppCopy.text('ui13788018'),
        icon: LucideIcons.send,
        fullWidth: !widget.pane,
        onTap: () {
          _closeSheet();
          widget.controller.sendFileToFriend(_friend);
        },
      );

  @override
  Widget build(BuildContext context) {
    final isOnline = _friend.isOnline.value;
    final name = _friend.friendDisplayName.trim().isNotEmpty
        ? _friend.friendDisplayName.trim()
        : _friend.friendEmail;
    final identity = Wrap(
      alignment: widget.pane ? WrapAlignment.start : WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 4,
      children: [
        Text(
          _friend.friendEmail,
          style: AppTokens.bodyMd.copyWith(
            fontSize: 13,
            color: AppTokens.mutedTextFor(context),
          ),
        ),
        FriendStatusPill(
          label: isOnline
              ? AppCopy.text('uibc3b88aa')
              : AppCopy.text('uic47c37c8'),
          tone: isOnline ? FriendPillTone.success : FriendPillTone.neutral,
        ),
      ],
    );
    final nameText = Text(
      name,
      textAlign: widget.pane ? TextAlign.start : TextAlign.center,
      style: AppTokens.displayMd.copyWith(
        fontSize: widget.pane ? 24 : 22,
        fontWeight: FontWeight.w700,
        color: AppTokens.textFor(context),
      ),
    );
    final avatar = FriendAvatar(
      label: name,
      photoUrl: _friend.photoUrl,
      online: isOnline,
      size: widget.pane ? 72 : 88,
    );

    if (widget.pane) return _buildPane(context, avatar, nameText, identity);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: avatar),
        const SizedBox(height: AppTokens.space16),
        nameText,
        const SizedBox(height: AppTokens.space8),
        identity,
        const SizedBox(height: AppTokens.space16),
        FriendDetailStats(friend: _friend),
        const SizedBox(height: AppTokens.space16),
        Row(children: [Expanded(child: _shareButton())]),
        const SizedBox(height: AppTokens.space16),
        FriendDetailActionList(actions: _actions()),
      ],
    );
  }

  Widget _buildPane(
    BuildContext context,
    Widget avatar,
    Widget nameText,
    Widget identity,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(AppTokens.space24),
          decoration: BoxDecoration(
            color: AppTokens.cardFor(context),
            borderRadius: BorderRadius.circular(AppTokens.r28),
            border: Border.all(color: AppTokens.subtleBorderFor(context)),
          ),
          child: LayoutBuilder(builder: (context, constraints) {
            final inline = constraints.maxWidth >= 560;
            final header = Row(
              children: [
                avatar,
                const SizedBox(width: AppTokens.space20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      nameText,
                      const SizedBox(height: 6),
                      identity,
                    ],
                  ),
                ),
                if (inline) ...[
                  const SizedBox(width: AppTokens.space16),
                  _shareButton(),
                ],
              ],
            );
            if (inline) return header;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                header,
                const SizedBox(height: AppTokens.space16),
                _shareButton(),
              ],
            );
          }),
        ),
        const SizedBox(height: AppTokens.space16),
        FriendDetailStats(friend: _friend),
        const SizedBox(height: AppTokens.space20),
        FriendDetailActionChips(actions: _actions()),
      ],
    );
  }
}
