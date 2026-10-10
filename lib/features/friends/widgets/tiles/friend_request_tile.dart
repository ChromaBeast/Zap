import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/friends/models/friend_request_model.dart';
import 'package:zap/features/friends/widgets/tiles/friend_tile_components.dart';

class FriendRequestTile extends StatelessWidget {
  final FriendRequest request;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
  final VoidCallback? onBlock;

  const FriendRequestTile({
    super.key,
    required this.request,
    this.onAccept,
    this.onReject,
    this.onBlock,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayName = request.fromDisplayName.trim();
    final email = request.fromEmail.trim();
    final primaryLabel = displayName.isNotEmpty ? displayName : email;
    final secondaryLabel = displayName.isNotEmpty &&
            displayName.toLowerCase() != email.toLowerCase()
        ? 'Incoming request \u2022 $email'
        : 'Incoming request';

    return FriendCardSurface(
      borderColor: AppTheme.primaryColor.withValues(alpha: 0.14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FriendInitialAvatar(
                label: primaryLabel,
                isOnline: true,
                accent: AppTheme.primaryColor,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        primaryLabel,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        secondaryLabel,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.62),
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              PopupMenuButton<String>(
                tooltip: AppCopy.text('ui3074e04b'),
                onSelected: (value) {
                  if (value == 'block') {
                    onBlock?.call();
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem<String>(
                    value: 'block',
                    child: Text(AppCopy.text('uibd074002')),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FriendActionButton(
                  icon: Icons.check_rounded,
                  label: AppCopy.text('ui50b26149'),
                  onPressed: onAccept,
                  prominent: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FriendActionButton(
                  icon: Icons.close_rounded,
                  label: AppCopy.text('ui58eaef39'),
                  onPressed: onReject,
                  destructive: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
