import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/features/friends/models/friend_request_model.dart';
import 'package:zap/features/friends/widgets/tiles/friend_tile_components.dart';

/// Figma "Friend Tile" (Type=Outgoing): Pending pill and a cancel ✕.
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
    final primaryLabel = request.toDisplayName.trim().isNotEmpty
        ? request.toDisplayName.trim()
        : request.toIdentifier.trim().isNotEmpty
            ? request.toIdentifier.trim()
            : request.toEmail.trim().isNotEmpty
                ? request.toEmail.trim()
                : AppCopy.text('uiZapUser');
    final identifier = request.toIdentifier.trim().isNotEmpty
        ? request.toIdentifier.trim()
        : request.toEmail.trim();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Row(
        children: [
          FriendAvatar(label: primaryLabel),
          const SizedBox(width: 12),
          Expanded(
            child: FriendTileText(
              title: primaryLabel,
              subtitle: identifier.isNotEmpty && identifier != primaryLabel
                  ? identifier
                  : null,
            ),
          ),
          const SizedBox(width: 8),
          FriendStatusPill(
            label: AppCopy.text('ui3352afdc'),
            tone: FriendPillTone.neutral,
          ),
          const SizedBox(width: 4),
          FriendIconButton(
            icon: LucideIcons.x,
            tooltip: AppCopy.text('ui35afca3b'),
            onPressed: onCancel,
          ),
        ],
      ),
    );
  }
}
