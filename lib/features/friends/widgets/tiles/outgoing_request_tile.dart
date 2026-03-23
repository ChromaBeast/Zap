import 'package:flutter/material.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/features/friends/models/friend_request_model.dart';
import 'package:unishare_app/features/friends/widgets/tiles/friend_tile_components.dart';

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
    final primaryLabel = request.toEmail.trim();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: theme.dividerColor.withValues(alpha: 0.85),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FriendInitialAvatar(
            label: primaryLabel,
            isOnline: false,
            accent: AppTheme.primaryColor,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  primaryLabel,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 10),
                const FriendMetaPill(
                  label: 'Awaiting reply',
                  color: AppTheme.primaryColor,
                  icon: Icons.schedule_send_rounded,
                ),
                const SizedBox(height: 16),
                FriendActionChip(
                  icon: Icons.cancel_outlined,
                  label: 'Cancel Request',
                  onPressed: onCancel,
                  color: Colors.red.shade600,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
