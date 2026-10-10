import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_avatar.dart';
import 'package:zap/core/widgets/app_bottom_sheet.dart';
import 'package:zap/core/widgets/app_button.dart';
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
              AppAvatar(
                initials: name.substring(0, 1).toUpperCase(),
                size: 80,
                statusColor: isOnline ? AppTokens.signalGreen : Colors.grey,
              ),
              const SizedBox(height: AppTokens.space16),
              Text(
                name,
                style: AppTokens.displayMd.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTokens.textFor(context),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                widget.friend.friendEmail,
                style: AppTokens.bodyMd.copyWith(
                  color: AppTokens.mutedTextFor(context),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTokens.space8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isOnline
                      ? AppTokens.signalGreen.withValues(alpha: 0.08)
                      : theme.dividerColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isOnline
                      ? AppCopy.text('uibc3b88aa')
                      : AppCopy.text('uic47c37c8'),
                  style: AppTokens.label.copyWith(
                    color: isOnline
                        ? AppTokens.signalGreen
                        : AppTokens.mutedTextFor(context),
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTokens.space24),
        const Divider(),
        const SizedBox(height: AppTokens.space16),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: AppCopy.text('ui13788018'),
                icon: LucideIcons.send,
                onTap: () {
                  Navigator.pop(context);
                  widget.controller.sendFileToFriend(widget.friend);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTokens.space12),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: isFavorite
                    ? AppCopy.text('ui95ed8147')
                    : AppCopy.text('ui90dc84ec'),
                icon:
                    isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                variant: AppButtonVariant.secondary,
                onTap: () {
                  setState(() {
                    widget.controller.toggleFavorite(widget.friend);
                  });
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppButton(
                label: AppCopy.text('ui1b6055cb'),
                icon: LucideIcons.user_minus,
                variant: AppButtonVariant.destructive,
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
