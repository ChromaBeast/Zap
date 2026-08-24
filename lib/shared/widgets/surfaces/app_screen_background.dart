import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

class AppScreenBackground extends StatelessWidget {
  final Widget child;

  const AppScreenBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        // Warm token base with a faint brand-accent wash in the upper-left.
        gradient: RadialGradient(
          center: const Alignment(-0.8, -0.6),
          radius: 1.4,
          colors: [
            AppTokens.signalBlue.withValues(alpha: isDark ? 0.10 : 0.06),
            if (isDark) AppTokens.bgDark else AppTokens.bg,
          ],
          stops: const [0.0, 1.0],
        ),
      ),
      child: child,
    );
  }
}
