import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Reusable modern checkbox row for auth screens.
///
/// Features smooth animated states and an accessible 44px tap target.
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
    return Semantics(
      checked: value,
      role: SemanticsRole.checkbox,
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(AppTokens.r8),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppTokens.space6,
            horizontal: AppTokens.space2,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: AppMotion.quick,
                curve: AppMotion.ease,
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: value
                      ? AppTokens.signalBlue
                      : AppTokens.elevatedFor(context),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: value
                        ? AppTokens.signalBlue
                        : AppTokens.mutedTextFor(context)
                            .withValues(alpha: 0.45),
                    width: 1.5,
                  ),
                  boxShadow: value
                      ? AppTokens.glow(AppTokens.signalBlue, 8)
                      : null,
                ),
                child: value
                    ? const Icon(
                        LucideIcons.check,
                        size: 14,
                        color: Colors.white,
                      )
                    : null,
              ),
              const SizedBox(width: AppTokens.space10),
              if (labelText != null)
                Text(
                  labelText!,
                  style: AppTokens.bodyMd.copyWith(
                    color: AppTokens.textFor(context),
                    fontWeight: FontWeight.w500,
                  ),
                )
              else
                Flexible(child: label!),
            ],
          ),
        ),
      ),
    );
  }
}
