import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Reusable modern checkbox row for auth screens.
class AuthCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final Widget? label;
  final String? labelText;

  const AuthCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.labelText,
  }) : assert(label != null || labelText != null);

  @override
  Widget build(BuildContext context) {
    const activeColor = Color(0xFF6E56CF);
    final isDark = AppTokens.isDark(context);

    return Semantics(
      checked: value,
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(AppTokens.r8),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppTokens.space4,
            horizontal: AppTokens.space2,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: AppMotion.quick,
                curve: AppMotion.ease,
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: value
                      ? activeColor
                      : (isDark ? const Color(0xFF1E1D1B) : Colors.white),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: value
                        ? activeColor
                        : (isDark ? const Color(0xFF3E3D3A) : const Color(0xFFCBD5E1)),
                    width: 1.5,
                  ),
                  boxShadow: value
                      ? [
                          BoxShadow(
                            color: activeColor.withValues(alpha: 0.25),
                            blurRadius: 8,
                          ),
                        ]
                      : null,
                ),
                child: value
                    ? const Icon(
                        LucideIcons.check,
                        size: 13,
                        color: Colors.white,
                      )
                    : null,
              ),
              const SizedBox(width: AppTokens.space8),
              Flexible(
                child: label ??
                    Text(
                      labelText!,
                      style: AppTokens.bodyMd.copyWith(
                        color: AppTokens.textFor(context),
                        fontWeight: FontWeight.w500,
                        fontSize: 13.5,
                      ),
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
