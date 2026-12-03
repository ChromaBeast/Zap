import 'package:zap/core/theme/app_directional_icons.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/shared/widgets/common/home_icon_tile.dart';

/// Readable recipient row with pointer and keyboard activation.
class CircularTargetCard extends StatelessWidget {
  const CircularTargetCard({super.key, required this.target});
  final PickerTarget target;

  @override
  Widget build(BuildContext context) {
    final role = AppCopy.text(target.isOwnDevice
        ? 'uiTargetRoleMyDevice'
        : target.kind == PickerTargetKind.friend
            ? 'uiTargetFriendFallback'
            : 'ui301a1bca'); // Nearby
    final guidance = target.connectionLabel;
    final subtitle =
        guidance == null || guidance.isEmpty ? role : '$role · $guidance';
    final status =
        AppCopy.text(target.isOnline ? 'uiTargetAvailable' : 'uic47c37c8');
    final online = target.isOnline;
    final dotColor = online
        ? AppTokens.successFor(context)
        : AppTokens.mutedTextFor(context);
    final radius = BorderRadius.circular(AppTokens.r20);
    final Widget leading = target.kind == PickerTargetKind.friend
        ? AppAvatar(
            imageUrl: target.imageUrl,
            initials: target.initials ?? 'U',
            statusColor: dotColor,
            size: 48)
        : HomeIconTile(
            icon: target.type == 'laptop'
                ? LucideIcons.laptop
                : LucideIcons.smartphone,
            size: 48,
            iconSize: 24,
            tone: online ? HomeTone.teal : HomeTone.neutral,
            foreground: online
                ? AppTokens.textFor(context)
                : AppTokens.mutedTextFor(context),
          );
    final Widget trailing =
        target.isOwnDevice && !online && target.onRemoveTap != null
            ? PopupMenuButton<String>(
                tooltip: AppCopy.text('uiManageSavedDevice'),
                onSelected: (_) => target.onRemoveTap!(),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'remove',
                    child: Text(AppCopy.text('uiRemoveSavedDevice')),
                  ),
                ],
              )
            : Icon(AppDirectionalIcons.chevronRight,
                size: 20, color: AppTokens.mutedTextFor(context));
    return Semantics(
      button: true,
      label: '${target.name}, $subtitle, $status',
      child: Material(
        color: AppTokens.cardFor(context),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: AppTokens.subtleBorderFor(context)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: target.onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
            child: Row(children: [
              Opacity(opacity: online ? 1 : 0.6, child: leading),
              const SizedBox(width: 14),
              Expanded(
                child: Opacity(
                  opacity: online ? 1 : 0.6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(target.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTokens.titleMd
                              .copyWith(color: AppTokens.textFor(context))),
                      const SizedBox(height: 4),
                      Row(children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                              color: dotColor, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTokens.bodyMd.copyWith(
                                  color: AppTokens.mutedTextFor(context))),
                        ),
                      ]),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              trailing,
            ]),
          ),
        ),
      ),
    );
  }
}

enum PickerTargetKind {
  nearby,
  friend,
  ownDevice,
}

class PickerTarget {
  final String name;
  final String type;
  final PickerTargetKind? kind;
  final String? initials;
  final String? imageUrl;
  final bool isOwnDevice;
  final bool isOnline;
  final String? connectionLabel;
  final VoidCallback onTap;
  final VoidCallback? onSendTap;
  final VoidCallback? onRemoveTap;

  PickerTarget({
    required this.name,
    required this.type,
    this.kind,
    this.initials,
    this.imageUrl,
    this.isOwnDevice = false,
    this.isOnline = false,
    required this.onTap,
    this.connectionLabel,
    this.onSendTap,
    this.onRemoveTap,
  });
}
