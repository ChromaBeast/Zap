import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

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
    final iconData = isLaptop ? Icons.laptop_mac : Icons.phone_android;

    final Color accentColor = target.initials != null
        ? AppTokens.signalPurple
        : (target.isOwnDevice ? AppTokens.signalAmber : AppTokens.signalBlue);

    return GestureDetector(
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
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      accentColor.withValues(alpha: 0.16),
                      accentColor.withValues(alpha: 0.04),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.35),
                    width: 1.4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: accentColor.withValues(alpha: 0.18),
                      blurRadius: 14,
                      spreadRadius: -1,
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: target.initials != null
                    ? Text(
                        target.initials!,
                        style: AppTokens.titleMd.copyWith(
                          color: accentColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      )
                    : Icon(
                        iconData,
                        color: accentColor,
                        size: 24,
                      ),
              ),
              const SizedBox(height: 8),
              Text(
                target.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppTokens.textFor(context),
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 2),
              if (target.directReady) ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTokens.signalGreen.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppTokens.rFull),
                  ),
                  child: Text(
                    'Direct · faster',
                    style: AppTokens.label.copyWith(
                      color: AppTokens.signalGreen,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
              ],
              Text(
                target.initials != null
                    ? 'Friend'
                    : (target.isOwnDevice ? 'My device' : (isLaptop ? 'PC' : 'Phone')),
                style: AppTokens.label.copyWith(
                  color: AppTokens.mutedTextFor(context),
                  fontSize: 9.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PickerTarget {
  final String name;
  final String type;
  final String? initials;
  final bool isOwnDevice;

  /// Same-network direct transfer (LAN socket / nearby) is available to this
  /// target — surfaces the 'Direct · faster' badge.
  final bool directReady;
  final VoidCallback onTap;
  final VoidCallback? onSendTap;

  PickerTarget({
    required this.name,
    required this.type,
    this.initials,
    this.isOwnDevice = false,
    this.directReady = false,
    required this.onTap,
    this.onSendTap,
  });
}
