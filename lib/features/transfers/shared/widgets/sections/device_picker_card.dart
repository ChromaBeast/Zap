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
    final status =
        target.connectionLabel ?? (target.isOnline ? 'Available' : 'Offline');
    return Semantics(
      button: true,
      label: '${target.name}, $role, $status',
      child: AppCard(
        onTap: target.onTap,
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          if (target.imageUrl != null || target.initials != null)
            AppAvatar(
                imageUrl: target.imageUrl,
                initials: target.initials ?? 'U',
                size: 40)
          else
            Icon(
                target.type == 'laptop'
                    ? Icons.laptop_rounded
                    : Icons.devices_rounded,
                size: 28,
                color: AppTokens.mutedTextFor(context)),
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
              Text('$role · $status',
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
              tooltip: 'Manage saved device',
              onSelected: (_) => target.onRemoveTap!(),
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'remove',
                  child: Text('Remove saved device'),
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
