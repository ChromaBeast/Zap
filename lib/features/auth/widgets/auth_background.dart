import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// A cropped brand wordmark that stays clear of the auth form.
class AuthBackground extends StatelessWidget {
  final bool keyboardVisible;

  const AuthBackground({super.key, required this.keyboardVisible});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: IgnorePointer(
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxHeight < 560 || keyboardVisible) {
              return const SizedBox.shrink();
            }

            final width = constraints.maxWidth;
            final isDesktop = width >= 1024;
            // The centered form is 440 wide, with 24px of breathing room.
            final wordmarkWidth = isDesktop
                ? ((width / 2 - 244) / 0.82).clamp(0.0, 520.0)
                : (width * 0.58).clamp(180.0, 280.0);
            final wordmarkHeight = wordmarkWidth * 0.58;
            final top = isDesktop
                ? constraints.maxHeight * 0.12
                : MediaQuery.paddingOf(context).top + 80 - wordmarkHeight;

            return ClipRect(
              child: Stack(
                children: [
                  Positioned(
                    top: top,
                    right: -wordmarkWidth * 0.18,
                    width: wordmarkWidth,
                    height: wordmarkHeight,
                    child: FittedBox(
                      fit: BoxFit.contain,
                      alignment: Alignment.centerRight,
                      child: Text(
                        'Zap',
                        key: const ValueKey('auth-background-wordmark'),
                        textDirection: TextDirection.ltr,
                        textScaler: TextScaler.noScaling,
                        style: AppTokens.displayMd.copyWith(
                          fontSize: 200,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -5,
                          height: 1,
                          color: AppTokens.isDark(context)
                              ? Colors.white.withValues(alpha: 0.035)
                              : AppTokens.signalBlue.withValues(alpha: 0.075),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
