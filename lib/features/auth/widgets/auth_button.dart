import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_pressable.dart';
import 'package:zap/core/widgets/app_progress_indicator.dart';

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
    final primaryColor = backgroundColor ?? AppTokens.primaryDark;

    // Disabled buttons drop to a quiet sunken fill with muted ink rather than
    // a washed-out blue, matching the design system's disabled state.
    final bg = !enabled && !isLoading
        ? AppTokens.elevatedFor(context)
        : isOutlined
            ? AppTokens.cardFor(context)
            : primaryColor;
    final fg = !enabled && !isLoading
        ? AppTokens.mutedTextFor(context)
        : isOutlined
            ? AppTokens.textFor(context)
            : Colors.white;
    final border = isOutlined && enabled
        ? Border.all(color: AppTokens.borderFor(context))
        : null;

    return AppPressable(
      onTap: enabled ? onTap : null,
      builder: (context,
          {required hovered, required pressed, required focused}) {
        return AnimatedContainer(
          duration: AppMotion.quick,
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: hovered && enabled ? Color.lerp(bg, fg, 0.06) : bg,
            borderRadius: BorderRadius.circular(AppTokens.r16),
            border: border,
          ),
          alignment: Alignment.center,
          child: AnimatedScale(
            scale: pressed ? 0.98 : 1.0,
            duration: AppMotion.quick,
            child: isLoading
                ? AppProgressIndicator(
                    semanticsLabel: label,
                    size: 22,
                    strokeWidth: 2.5,
                    color: fg,
                    trackColor: fg.withValues(alpha: 0.20),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        icon!,
                        const SizedBox(width: AppTokens.space8),
                      ],
                      Flexible(
                          child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: AppTokens.body.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      )),
                    ],
                  ),
          ),
        );
      },
    );
  }
}
