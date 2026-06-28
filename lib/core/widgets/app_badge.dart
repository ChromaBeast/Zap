import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

class AppBadge extends StatelessWidget {
  final Widget child;
  final int count;
  final bool showZero;
  final Color color;

  const AppBadge({
    super.key,
    required this.child,
    required this.count,
    this.showZero = false,
    this.color = AppTokens.signalRose,
  });

  @override
  Widget build(BuildContext context) {
    if (count == 0 && !showZero) {
      return child;
    }

    final countStr = count > 99 ? '99+' : count.toString();

    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          top: -4,
          right: -4,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            constraints: const BoxConstraints(
              minWidth: 16,
              minHeight: 16,
            ),
            child: Center(
              child: Text(
                countStr,
                style: AppTokens.label.copyWith(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
