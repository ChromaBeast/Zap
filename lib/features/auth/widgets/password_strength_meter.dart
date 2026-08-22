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

  static const _steps = <({double max, String label, Color color})>[
    (max: 0.25, label: 'Weak', color: AppTokens.signalRose),
    (max: 0.50, label: 'Fair', color: AppTokens.signalAmber),
    (max: 0.75, label: 'Good', color: AppTokens.signalAmber),
    (max: 1.00, label: 'Strong', color: AppTokens.signalGreen),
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
        label: visible ? 'Password strength' : null,
        value: visible ? step.label : null,
        child: Padding(
          padding: const EdgeInsets.only(top: AppTokens.space8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // animate: false — the bar's default is a looping shimmer for
              // in-flight transfers. A password meter is not in flight.
              AppProgressBar(
                value: strength,
                color: step.color,
                height: 6,
                animate: false,
              ),
              const SizedBox(height: AppTokens.space4),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  step.label,
                  style: AppTokens.label.copyWith(color: step.color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
