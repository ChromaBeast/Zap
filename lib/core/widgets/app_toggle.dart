import 'package:flutter/material.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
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
    final control = M3ESwitch(
      value: value,
      onChanged: onChanged == null
          ? null
          : (next) {
              AppHaptics.fire(AppHapticTier.selection);
              onChanged!(next);
            },
      semanticLabel: semanticLabel ?? label,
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
          IgnorePointer(child: control),
        ],
      ),
    );
  }
}
