import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Reusable modern checkbox row styled with Zap brand tokens.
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
    final activeColor = AppTokens.signalBlue;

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
                      : AppTokens.elevatedFor(context),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: value
                        ? activeColor
                        : AppTokens.borderFor(context).withValues(alpha: 0.55),
                    width: 1.5,
                  ),
                  boxShadow: value
                      ? AppTokens.glow(activeColor, 8)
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
