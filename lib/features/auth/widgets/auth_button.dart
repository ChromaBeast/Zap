import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_pressable.dart';

/// Primary & secondary action button styled with Zap brand tokens.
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
    final enabled = onTap != null && !isLoading;
    final primaryColor = backgroundColor ?? AppTokens.signalBlue;

    final bg = isOutlined
        ? AppTokens.elevatedFor(context)
        : primaryColor;
    final fg = isOutlined
        ? AppTokens.textFor(context)
        : Colors.white;
    final border = isOutlined
        ? Border.all(
            color: AppTokens.borderFor(context),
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
                ? AppTokens.glow(primaryColor, pressed ? 12 : 20)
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
