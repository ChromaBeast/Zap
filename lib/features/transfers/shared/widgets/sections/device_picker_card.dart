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
    return Semantics(
      button: true,
      label: '${target.name}, $subtitle, $status',
      child: Material(
        color: AppTokens.cardFor(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.r20),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: target.onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
            child: Row(children: [
              Opacity(
                opacity: online ? 1 : 0.6,
                child: _TargetLeading(target: target, dotColor: dotColor),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Opacity(
                  opacity: online ? 1 : 0.6,
                  child: _TargetText(
                    name: target.name,
                    subtitle: subtitle,
                    dotColor: dotColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _TargetTrailing(target: target),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Friend avatar, or a device glyph for nearby peers and own devices.
class _TargetLeading extends StatelessWidget {
  const _TargetLeading({required this.target, required this.dotColor});

  final PickerTarget target;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    if (target.kind == PickerTargetKind.friend) {
      return AppAvatar(
        imageUrl: target.imageUrl,
        initials: target.initials ?? 'U',
        statusColor: dotColor,
        size: 48,
      );
    }
    final online = target.isOnline;
    final scheme = Theme.of(context).colorScheme;
    // Online devices sit on the brand container (Light / Dark tile).
    return HomeIconTile(
      icon:
          target.type == 'laptop' ? LucideIcons.laptop : LucideIcons.smartphone,
      size: 48,
      iconSize: 24,
      tone: HomeTone.neutral,
      background: online ? scheme.primaryContainer : null,
      foreground: online
          ? scheme.onPrimaryContainer
          : AppTokens.mutedTextFor(context),
    );
  }
}

/// Name over a status dot and subtitle.
class _TargetText extends StatelessWidget {
  const _TargetText({
    required this.name,
    required this.subtitle,
    required this.dotColor,
  });

  final String name;
  final String subtitle;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style:
                AppTokens.titleMd.copyWith(color: AppTokens.textFor(context))),
        const SizedBox(height: 4),
        Row(children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTokens.bodyMd
                    .copyWith(color: AppTokens.mutedTextFor(context))),
          ),
        ]),
      ],
    );
  }
}

/// A remove menu for an offline saved device, an outlined Send pill for an
/// online one, otherwise a chevron.
class _TargetTrailing extends StatelessWidget {
  const _TargetTrailing({required this.target});

  final PickerTarget target;

  @override
  Widget build(BuildContext context) {
    final onRemoveTap = target.onRemoveTap;
    if (target.isOwnDevice && !target.isOnline && onRemoveTap != null) {
      return PopupMenuButton<String>(
        tooltip: AppCopy.text('uiManageSavedDevice'),
        onSelected: (_) => onRemoveTap(),
        itemBuilder: (_) => [
          PopupMenuItem(
            value: 'remove',
            child: Text(AppCopy.text('uiRemoveSavedDevice')),
          ),
        ],
      );
    }
    if (target.isOnline) {
      // Same action as tapping the row; the pill just makes it visible, so
      // it adds no extra screen reader node or tab stop.
      return ExcludeSemantics(
        child: ExcludeFocus(
          child: AppButton(
            label: AppCopy.text('uif28e14cf'), // Send
            size: AppButtonSize.small,
            variant: AppButtonVariant.secondary,
            onTap: target.onSendTap ?? target.onTap,
          ),
        ),
      );
    }
    return Icon(AppDirectionalIcons.chevronRight,
        size: 20, color: AppTokens.mutedTextFor(context));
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
