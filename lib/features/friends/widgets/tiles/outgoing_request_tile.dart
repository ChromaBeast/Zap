import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/friends/models/friend_request_model.dart';
import 'package:zap/features/friends/widgets/tiles/friend_tile_components.dart';

class OutgoingRequestTile extends StatelessWidget {
  final FriendRequest request;
  final VoidCallback? onCancel;

  const OutgoingRequestTile({
    super.key,
    required this.request,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryLabel = request.toDisplayName.trim().isNotEmpty
        ? request.toDisplayName.trim()
        : request.toIdentifier.trim().isNotEmpty
            ? request.toIdentifier.trim()
            : request.toEmail.trim().isNotEmpty
                ? request.toEmail.trim()
                : 'Zap user';
    final identifier = request.toIdentifier.trim().isNotEmpty
        ? request.toIdentifier.trim()
        : request.toEmail.trim();

    return FriendCardSurface(
      borderColor: theme.dividerColor.withValues(alpha: 0.85),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FriendInitialAvatar(
                label: primaryLabel,
                isOnline: false,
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
                        identifier.isNotEmpty && identifier != primaryLabel
                            ? AppCopy.text(
                                'ui75995d2b', [(identifier).toString()])
                            : AppCopy.text('ui3352afdc'),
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
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FriendActionButton(
                  icon: Icons.cancel_outlined,
                  label: AppCopy.text('ui35afca3b'),
                  onPressed: onCancel,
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
