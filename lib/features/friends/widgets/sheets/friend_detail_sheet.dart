import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_avatar.dart';
import 'package:zap/core/widgets/zap_bottom_sheet.dart';
import 'package:zap/core/widgets/zap_button.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/models/friend_model.dart';

class FriendDetailSheet extends StatefulWidget {
  const FriendDetailSheet({
    super.key,
    required this.friend,
    required this.controller,
  });

  final Friend friend;
  final FriendsFeatureState controller;

  static Future<void> show(BuildContext context, Friend friend, FriendsFeatureState controller) {
    return ZapBottomSheet.show<void>(
      context: context,
      title: 'Friend Details',
      child: FriendDetailSheet(friend: friend, controller: controller),
    );
  }

  @override
  State<FriendDetailSheet> createState() => _FriendDetailSheetState();
}

class _FriendDetailSheetState extends State<FriendDetailSheet> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOnline = widget.friend.isOnline.value;
    final isFavorite = widget.friend.isFavorite;

    final name = widget.friend.friendDisplayName.trim().isNotEmpty
        ? widget.friend.friendDisplayName.trim()
        : widget.friend.friendEmail;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Column(
            children: [
              ZapAvatar(
                initials: name.substring(0, 1).toUpperCase(),
                size: 80,
                statusColor: isOnline ? ZapTokens.signalGreen : Colors.grey,
              ),
              const SizedBox(height: ZapTokens.space16),
              Text(
                name,
                style: ZapTokens.displayMd.copyWith(
                  fontWeight: FontWeight.bold,
                  color: ZapTokens.textFor(context),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                widget.friend.friendEmail,
                style: ZapTokens.bodyMd.copyWith(
                  color: ZapTokens.mutedTextFor(context),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: ZapTokens.space8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isOnline
                      ? ZapTokens.signalGreen.withValues(alpha: 0.08)
                      : theme.dividerColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isOnline ? 'Online' : 'Offline',
                  style: ZapTokens.label.copyWith(
                    color: isOnline ? ZapTokens.signalGreen : ZapTokens.mutedTextFor(context),
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: ZapTokens.space24),
        const Divider(),
        const SizedBox(height: ZapTokens.space16),
        Row(
          children: [
            Expanded(
              child: ZapButton(
                label: 'Quick Share Files',
                icon: LucideIcons.send,
                onTap: () {
                  Navigator.pop(context);
                  widget.controller.sendFileToFriend(widget.friend);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: ZapTokens.space12),
        Row(
          children: [
            Expanded(
              child: ZapButton(
                label: isFavorite ? 'Remove Favorite' : 'Mark Favorite',
                icon: isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                variant: ZapButtonVariant.secondary,
                onTap: () {
                  setState(() {
                    widget.controller.toggleFavorite(widget.friend);
                  });
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ZapButton(
                label: 'Remove Friend',
                icon: LucideIcons.user_minus,
                variant: ZapButtonVariant.destructive,
                onTap: () async {
                  Navigator.pop(context);
                  await widget.controller.removeFriend(widget.friend);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
