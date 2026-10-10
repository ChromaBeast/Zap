import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_progress_bar.dart';

/// Strength readout under the signup password field.
///
/// Always occupies its full height and fades in, rather than being inserted into
/// the tree on the first keystroke: the previous version shifted every field
/// below it down by the bar's height mid-typing. The bar also carries a text
/// label now, so the signal is not colour-only.
class PasswordStrengthMeter extends StatelessWidget {
  const PasswordStrengthMeter({super.key, required this.strength});

  /// 0.0 for an empty field, otherwise 0.25 to 1.0.
  final double strength;

  static List<({double max, String label, Color color})> get _steps => [
        (
          max: 0.25,
          label: AppCopy.text('ui6de87ae9'),
          color: AppTokens.signalRose
        ),
        (
          max: 0.50,
          label: AppCopy.text('ui82fa0d53'),
          color: AppTokens.signalAmber
        ),
        (
          max: 0.75,
          label: AppCopy.text('ui7a8c7df8'),
          color: AppTokens.signalAmber
        ),
        (
          max: 1.00,
          label: AppCopy.text('uidad409a'),
          color: AppTokens.signalGreen
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final step = _steps.firstWhere(
      (s) => strength <= s.max,
      orElse: () => _steps.last,
    );
    final visible = strength > 0;

    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: AppMotion.fadeFor(context, AppMotion.quick),
      curve: AppMotion.emphasizedOut,
      // The bar announces itself as "Progress, 50%", which is meaningless here.
      // Excluding it and relabelling leaves one node saying "Password strength,
      // Fair" — and nothing at all while the field is empty.
      child: Semantics(
        excludeSemantics: true,
        label: visible ? AppCopy.text('uif88ce2e9') : null,
        value: visible ? step.label : null,
        child: Padding(
          padding: const EdgeInsets.only(top: AppTokens.space4),
          child: Row(
            children: [
              Expanded(
                child: AppProgressBar(
                  value: strength,
                  color: step.color,
                  height: 4,
                  animate: false,
                ),
              ),
              const SizedBox(width: AppTokens.space8),
              Text(
                step.label,
                style: AppTokens.label.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: step.color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
