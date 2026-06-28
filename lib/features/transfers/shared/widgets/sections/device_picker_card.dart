import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

class CircularTargetCard extends StatelessWidget {
  final PickerTarget target;

  const CircularTargetCard({super.key, required this.target});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLaptop = target.type == 'laptop';
    final iconData = isLaptop ? Icons.laptop_mac : Icons.phone_android;
    final primaryColor = theme.colorScheme.primary;

    return GestureDetector(
      onTap: target.onTap,
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    primaryColor.withValues(alpha: 0.12),
                    primaryColor.withValues(alpha: 0.04),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(
                  color: primaryColor.withValues(alpha: 0.2),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withValues(alpha: 0.02),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: target.initials != null
                  ? Text(
                      target.initials!,
                      style: AppTokens.titleMd.copyWith(
                        color: primaryColor,
                        fontWeight: FontWeight.w900,
                      ),
                    )
                  : Icon(
                      iconData,
                      color: primaryColor,
                      size: 22,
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
              ),
            ),
            const SizedBox(height: 1),
            Text(
              target.initials != null ? 'Friend' : (isLaptop ? 'PC' : 'Phone'),
              style: AppTokens.label.copyWith(
                color: AppTokens.mutedTextFor(context),
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PickerTarget {
  final String name;
  final String type;
  final double signalStrength;
  final String? initials;
  final VoidCallback onTap;
  final VoidCallback? onSendTap;

  PickerTarget({
    required this.name,
    required this.type,
    required this.signalStrength,
    this.initials,
    required this.onTap,
    this.onSendTap,
  });
}
