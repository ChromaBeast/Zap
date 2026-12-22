import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/friends/models/friend_request_model.dart';
import 'package:zap/features/friends/widgets/tiles/friend_tile_components.dart';
import 'package:zap/shared/utils/locale_format.dart';

/// Figma "Friend Tile" (Type=Incoming): the name gets the full row width
/// (two lines for long names), with tonal Accept and decline ✕ on a line
/// under it and the block action kept in the overflow menu.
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
    final displayName = request.fromDisplayName.trim();
    final email = request.fromEmail.trim();
    final primaryLabel = displayName.isNotEmpty ? displayName : email;
    final secondaryLabel = displayName.isNotEmpty &&
            displayName.toLowerCase() != email.toLowerCase()
        ? AppCopy.text('uiIncomingRequestFrom', [email])
        : AppCopy.text('ui67dde974');
    // The time leads so a long email never cuts it off.
    final subtitle = '${LocaleFormat.when(request.createdAt)} · $secondaryLabel';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FriendAvatar(label: primaryLabel),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FriendTileText(
                  title: primaryLabel,
                  subtitle: subtitle,
                  titleMaxLines: 2,
                ),
                const SizedBox(height: AppTokens.space8),
                Wrap(
                  spacing: AppTokens.space4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    FriendTonalButton(
                      label: AppCopy.text('ui50b26149'),
                      onPressed: onAccept,
                    ),
                    FriendIconButton(
                      icon: LucideIcons.x,
                      tooltip: AppCopy.text('ui58eaef39'),
                      onPressed: onReject,
                    ),
                  ],
                ),
              ],
            ),
          ),
          _RequestMenu(onBlock: onBlock),
        ],
      ),
    );
  }
}

/// Overflow menu holding Block.
class _RequestMenu extends StatelessWidget {
  const _RequestMenu({required this.onBlock});

  final VoidCallback? onBlock;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 32,
      child: PopupMenuButton<String>(
        tooltip: AppCopy.text('ui3074e04b'),
        padding: EdgeInsets.zero,
        icon: Icon(
          LucideIcons.ellipsis_vertical,
          size: 18,
          color: AppTokens.mutedTextFor(context),
        ),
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
    );
  }
}
