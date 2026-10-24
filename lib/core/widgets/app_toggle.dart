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
    // The M3ESwitch's own onChanged already fires the selection haptic, so
    // we must not fire one here to avoid a double-haptic on every toggle.
    if (onChanged == null) return;
    onChanged!(!value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final expressiveTheme = M3ETheme.of(context);
    final toggleScheme = expressiveTheme.colorScheme.copyWith(
      primary: isDark ? AppTokens.signalBlue : AppTokens.primaryDark,
      onPrimary: Colors.white,
      primaryContainer: Colors.white,
      surface: isDark ? AppTokens.surfaceDark : AppTokens.surface,
      surfaceContainerHighest:
          isDark ? AppTokens.border : AppTokens.lightBorder,
      onSurface: AppTokens.textFor(context),
      onSurfaceVariant:
          isDark ? AppTokens.inkPrimaryDk : AppTokens.inkSecondary,
      outline: isDark ? AppTokens.inkSecDk : AppTokens.inkSecondary,
    );
    final control = M3ETheme(
      data: expressiveTheme.copyWith(colorScheme: toggleScheme),
      child: M3ESwitch(
        value: value,
        onChanged: onChanged == null
            ? null
            : (next) {
                AppHaptics.fire(AppHapticTier.selection);
                onChanged!(next);
              },
        semanticLabel: semanticLabel ?? label,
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
          IgnorePointer(child: control),
        ],
      ),
    );
  }
}
