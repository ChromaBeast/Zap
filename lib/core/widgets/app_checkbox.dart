import 'package:material_ui/material_ui.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_haptics.dart';

/// Material 3 Expressive checkbox with Zap tokens and haptics.
class AppCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget? label;
  final String? labelText;
  final String? semanticLabel;

  const AppCheckbox({
    super.key,
    required this.value,
    this.onChanged,
    this.label,
    this.labelText,
    this.semanticLabel,
  }) : assert(
          label == null || labelText == null,
          'Cannot provide both label and labelText',
        );

  @override
  Widget build(BuildContext context) {
    final effectiveLabel = label ??
        (labelText != null
            ? Text(
                labelText!,
                style: AppTokens.bodyMd.copyWith(
                  color: AppTokens.textFor(context),
                  fontWeight: FontWeight.w500,
                  fontSize: 13.5,
                ),
              )
            : null);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final expressiveTheme = M3ETheme.of(context);
    // Figma checkbox: 24 px box in brand blue, flush with the row's edge. The
    // whole row is the tap target, so the box needs no padding slot.
    final scheme = expressiveTheme.colorScheme.copyWith(
      primary: isDark ? AppTokens.signalBlue : AppTokens.primaryDark,
      onPrimary: Colors.white,
    );
    final control = M3ETheme(
      data: expressiveTheme.copyWith(colorScheme: scheme),
      child: M3ECheckbox(
        value: value,
        boxSize: 24,
        hitSize: 24,
        targetSize: 24,
        onChanged: onChanged == null
            ? null
            : (next) {
                AppHaptics.fire(AppHapticTier.selection);
                onChanged!(next ?? false);
              },
        semanticLabel: semanticLabel ?? labelText,
      ),
    );

    if (effectiveLabel == null) {
      return control;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onChanged == null
          ? null
          : () {
              AppHaptics.fire(AppHapticTier.selection);
              onChanged!(!value);
            },
      // The whole labelled row is the 48dp touch target.
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            IgnorePointer(child: control),
            const SizedBox(width: AppTokens.space8),
            Flexible(child: effectiveLabel),
          ],
        ),
      ),
    );
  }
}
