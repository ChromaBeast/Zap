import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';

/// Spring toggle with a selection-click haptic on every value change.
class ZapToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;
  final String? label;
  final String? subtitle;

  const ZapToggle({
    super.key,
    required this.value,
    this.onChanged,
    this.semanticLabel,
    this.label,
    this.subtitle,
  });

  void _toggle() {
    if (onChanged == null) return;
    HapticFeedback.selectionClick();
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
          duration: ZapMotion.normal,
          curve: ZapMotion.spring,
          width: 52,
          height: 32,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: value
                ? ZapTokens.signalBlue.withValues(alpha: 0.34)
                : ZapTokens.elevatedFor(context),
            borderRadius: BorderRadius.circular(ZapTokens.rFull),
            boxShadow: value ? ZapTokens.glow(ZapTokens.signalBlue, 18) : null,
          ),
          child: AnimatedAlign(
            duration: ZapMotion.normal,
            curve: ZapMotion.spring,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: value
                    ? ZapTokens.signalBlue
                    : ZapTokens.mutedTextFor(context),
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

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (label != null)
                Text(
                  label!,
                  style: ZapTokens.titleMd.copyWith(
                    color: ZapTokens.textFor(context),
                  ),
                ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: ZapTokens.bodyMd.copyWith(
                    color: ZapTokens.mutedTextFor(context),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: ZapTokens.space12),
        control,
      ],
    );
  }
}
