import 'package:material_ui/material_ui.dart';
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
    final scheme = theme.colorScheme;
    final expressiveTheme = M3ETheme.of(context);
    final toggleScheme = expressiveTheme.colorScheme.copyWith(
      primary: AppTokens.brandFor(context),
      onPrimary: Colors.white,
      primaryContainer: Colors.white,
      surface: scheme.surfaceContainer,
      // Off state: light track, visible outline, mid-grey thumb (the switch
      // draws its idle thumb and its border with `outline`).
      surfaceContainerHighest: scheme.surfaceContainerHighest,
      onSurface: scheme.onSurface,
      onSurfaceVariant: isDark ? scheme.onSurface : scheme.onSurfaceVariant,
      outline: scheme.outline,
    );
    // Figma switch: 52×32 track, deep blue when on.
    final control = SizedBox(
      width: 52,
      height: 32,
      child: FittedBox(
        fit: BoxFit.contain,
        child: _buildSwitch(expressiveTheme, toggleScheme),
      ),
    );

    if (label == null && subtitle == null) {
      // The 32dp track keeps a 48dp touch target around it.
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: _toggle,
        child: SizedBox(
          height: 48,
          child: Align(widthFactor: 1, child: control),
        ),
      );
    }

    return _buildLabelled(context, control);
  }

  Widget _buildSwitch(M3EThemeData expressiveTheme, M3EColorScheme scheme) {
    return M3ETheme(
      data: expressiveTheme.copyWith(colorScheme: scheme),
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
  }

  Widget _buildLabelled(BuildContext context, Widget control) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _toggle,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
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
                  if (subtitle != null) ...[
                    const SizedBox(height: AppTokens.space2),
                    Text(
                      subtitle!,
                      style: AppTokens.bodyMd.copyWith(
                        color: AppTokens.mutedTextFor(context),
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppTokens.space12),
            IgnorePointer(child: control),
          ],
        ),
      ),
    );
  }
}
