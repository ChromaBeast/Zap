import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_haptics.dart';

/// Spring toggle with a selection-click haptic on every value change.
class AppToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;
  final String? label;
  final String? subtitle;

  const AppToggle({
    super.key,
    required this.value,
    this.onChanged,
    this.semanticLabel,
    this.label,
    this.subtitle,
  });

  void _toggle() {
    if (onChanged == null) return;
    AppHaptics.fire(AppHapticTier.selection);
    onChanged!(!value);
  }

  @override
  Widget build(BuildContext context) {
    final control = Semantics(
      label: semanticLabel ?? label,
      toggled: value,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _toggle,
        child: AnimatedContainer(
          duration: AppMotion.normal,
          curve: AppMotion.spring,
          width: 52,
          height: 32,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: value
                ? AppTokens.signalBlue.withValues(alpha: 0.34)
                : AppTokens.elevatedFor(context),
            borderRadius: BorderRadius.circular(AppTokens.rFull),
            boxShadow: value ? AppTokens.glow(AppTokens.signalBlue, 18) : null,
          ),
          child: AnimatedAlign(
            duration: AppMotion.normal,
            curve: AppMotion.spring,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: value
                    ? AppTokens.signalBlue
                    : AppTokens.mutedTextFor(context),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );

    if (label == null && subtitle == null) {
      return control;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _toggle,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (label != null)
                  Text(
                    label!,
                    style: AppTokens.titleMd.copyWith(
                      color: AppTokens.textFor(context),
                    ),
                  ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: AppTokens.bodyMd.copyWith(
                      color: AppTokens.mutedTextFor(context),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppTokens.space12),
          control,
        ],
      ),
    );
  }
}
