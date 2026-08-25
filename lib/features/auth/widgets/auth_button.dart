import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_pressable.dart';

/// Primary & secondary action button matching the Qareer design inspiration.
class AuthButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool isLoading;
  final bool isOutlined;
  final Widget? icon;
  final Color? backgroundColor;

  const AuthButton({
    super.key,
    required this.label,
    this.onTap,
    this.isLoading = false,
    this.isOutlined = false,
    this.icon,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    final enabled = onTap != null && !isLoading;
    const purpleColor = Color(0xFF6E56CF);

    final bg = isOutlined
        ? (isDark ? const Color(0xFF1E1D1B) : Colors.white)
        : (backgroundColor ?? purpleColor);
    final fg = isOutlined
        ? AppTokens.textFor(context)
        : Colors.white;
    final border = isOutlined
        ? Border.all(
            color: isDark ? const Color(0xFF2E2D2A) : const Color(0xFFE2E8F0),
            width: 1.2,
          )
        : null;

    return AppPressable(
      onTap: enabled ? onTap : null,
      builder: (context, {required hovered, required pressed, required focused}) {
        return AnimatedContainer(
          duration: AppMotion.quick,
          height: 52,
          decoration: BoxDecoration(
            color: enabled ? bg : bg.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(16),
            border: border,
            boxShadow: !isOutlined && enabled
                ? [
                    BoxShadow(
                      color: (backgroundColor ?? purpleColor).withValues(
                        alpha: pressed ? 0.18 : 0.28,
                      ),
                      blurRadius: pressed ? 12 : 20,
                      offset: Offset(0, pressed ? 2 : 6),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: AnimatedScale(
            scale: pressed ? 0.98 : 1.0,
            duration: AppMotion.quick,
            child: isLoading
                ? SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      valueColor: AlwaysStoppedAnimation<Color>(fg),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        icon!,
                        const SizedBox(width: AppTokens.space8),
                      ],
                      Text(
                        label,
                        style: AppTokens.body.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}
