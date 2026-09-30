import 'package:flutter/material.dart';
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

    final control = M3ECheckbox(
      value: value,
      onChanged: onChanged == null
          ? null
          : (next) {
              AppHaptics.fire(AppHapticTier.selection);
              onChanged!(next ?? false);
            },
      semanticLabel: semanticLabel ?? labelText,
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
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          IgnorePointer(child: control),
          const SizedBox(width: AppTokens.space8),
          Flexible(child: effectiveLabel),
        ],
      ),
    );
  }
}
