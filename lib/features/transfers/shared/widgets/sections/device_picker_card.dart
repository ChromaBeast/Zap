import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';

class CircularTargetCard extends StatefulWidget {
  final PickerTarget target;

  const CircularTargetCard({super.key, required this.target});

  @override
  State<CircularTargetCard> createState() => _CircularTargetCardState();
}

class _CircularTargetCardState extends State<CircularTargetCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final target = widget.target;
    final isLaptop = target.type == 'laptop';
    final deviceIcon = isLaptop ? Icons.laptop_mac_rounded : Icons.phone_android_rounded;

    final roleLabel = target.isOwnDevice || target.kind == PickerTargetKind.ownDevice
        ? 'My device'
        : (target.kind == PickerTargetKind.friend
            ? 'Friend'
            : (target.kind == PickerTargetKind.nearby
                ? 'Nearby'
                : (target.initials != null ? 'Friend' : 'Nearby')));

    return Semantics(
      button: true,
      label: '${target.name}, ${target.isOnline ? "online" : "offline"}, $roleLabel',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: target.onTap,
        child: AnimatedScale(
          scale: _pressed ? 0.93 : 1.0,
          duration: AppTokens.quick,
          curve: AppTokens.spring,
          child: SizedBox(
            width: 76,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Main Target Avatar
                    if (target.imageUrl != null || target.initials != null) ...[
                      AppAvatar(
                        imageUrl: target.imageUrl,
                        initials: target.initials ?? 'U',
                        size: 56,
                      ),
                    ] else ...[
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTokens.signalBlue.withValues(alpha: 0.12),
                          border: Border.all(
                            color: AppTokens.signalBlue.withValues(alpha: 0.25),
                            width: 1.5,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          deviceIcon,
                          color: AppTokens.signalBlue,
                          size: 24,
                        ),
                      ),
                    ],

                    // Device Type Badge (for own devices)
                    if (target.isOwnDevice)
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: AppTokens.cardFor(context),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppTokens.borderFor(context),
                              width: 1,
                            ),
                          ),
                          child: Icon(
                            deviceIcon,
                            size: 12,
                            color: AppTokens.signalBlue,
                          ),
                        ),
                      ),

                    // Online status dot
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: target.isOnline
                              ? AppTokens.signalGreen
                              : AppTokens.textFor(context).withValues(alpha: 0.25),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppTokens.cardFor(context),
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  target.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppTokens.textFor(context),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  roleLabel,
                  style: AppTokens.label.copyWith(
                    color: AppTokens.mutedTextFor(context),
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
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
  final VoidCallback onTap;
  final VoidCallback? onSendTap;

  PickerTarget({
    required this.name,
    required this.type,
    this.kind,
    this.initials,
    this.imageUrl,
    this.isOwnDevice = false,
    this.isOnline = false,
    required this.onTap,
    this.onSendTap,
  });
}
