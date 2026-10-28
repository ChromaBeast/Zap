import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';

/// Readable recipient row with pointer and keyboard activation.
class CircularTargetCard extends StatelessWidget {
  const CircularTargetCard({super.key, required this.target});
  final PickerTarget target;

  @override
  Widget build(BuildContext context) {
    final role = target.isOwnDevice
        ? 'My device'
        : target.kind == PickerTargetKind.friend
            ? 'Friend'
            : 'Nearby';
    final guidance = target.connectionLabel;
    final subtitle =
        guidance == null || guidance.isEmpty ? role : '$role · $guidance';
    final status = target.isOnline ? 'Available' : 'Offline';
    final statusColor = target.isOnline
        ? AppTokens.signalGreen
        : AppTokens.mutedTextFor(context);
    return Semantics(
      button: true,
      label: '${target.name}, $subtitle, $status',
      child: AppCard(
        onTap: target.onTap,
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          if (target.kind == PickerTargetKind.friend)
            AppAvatar(
                imageUrl: target.imageUrl,
                initials: target.initials ?? 'U',
                statusColor: statusColor,
                size: 40)
          else
            SizedBox(
              width: 40,
              height: 40,
              child: Icon(
                  target.type == 'laptop'
                      ? Icons.laptop_rounded
                      : Icons.phone_android_rounded,
                  size: 28,
                  color: statusColor),
            ),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(target.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppTokens.textFor(context))),
              const SizedBox(height: 4),
              Text(subtitle,
                  style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: AppTokens.mutedTextFor(context))),
            ],
          )),
          const SizedBox(width: 8),
          if (target.isOwnDevice &&
              !target.isOnline &&
              target.onRemoveTap != null)
            PopupMenuButton<String>(
              tooltip: AppCopy.text('uiManageSavedDevice'),
              onSelected: (_) => target.onRemoveTap!(),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'remove',
                  child: Text(AppCopy.text('uiRemoveSavedDevice')),
                ),
              ],
            )
          else
            const Icon(Icons.chevron_right_rounded, size: 20),
        ]),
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
