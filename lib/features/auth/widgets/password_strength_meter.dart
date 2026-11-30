import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Strength readout under the signup password field: four 4px segments and a
/// "Password strength … Good" label row.
///
/// Always occupies its full height and fades in, so typing the first character
/// never shifts the fields below. The level is spelled out, so the signal is
/// not colour-only.
class PasswordStrengthMeter extends StatelessWidget {
  const PasswordStrengthMeter({super.key, required this.strength});

  /// 0.0 for an empty field, otherwise 0.25 to 1.0.
  final double strength;

  static const _labels = [
    'ui6de87ae9',
    'ui82fa0d53',
    'ui7a8c7df8',
    'uidad409a'
  ];

  Color _tone(BuildContext context, int filled) {
    if (filled <= 1) return AppTokens.dangerFor(context);
    if (filled == 2) {
      return AppTokens.isDark(context)
          ? AppTokens.signalAmber
          : AppTokens.warningStrong;
    }
    return AppTokens.successFor(context);
  }

  @override
  Widget build(BuildContext context) {
    final filled = (strength * 4).ceil().clamp(1, 4);
    final tone = _tone(context, filled);
    final label = AppCopy.text(_labels[filled - 1]);
    final visible = strength > 0;
    final caption = AppTokens.bodyMd.copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w500,
    );

    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: AppMotion.fadeFor(context, AppMotion.quick),
      curve: AppMotion.emphasizedOut,
      child: Semantics(
        excludeSemantics: true,
        label: visible ? AppCopy.text('uif88ce2e9') : null,
        value: visible ? label : null,
        child: Padding(
          padding: const EdgeInsets.only(top: AppTokens.space12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  for (var i = 0; i < 4; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Expanded(
                      child: AnimatedContainer(
                        duration: AppMotion.fadeFor(context, AppMotion.quick),
                        height: 4,
                        decoration: BoxDecoration(
                          color: i < filled
                              ? tone
                              : AppTokens.subtleBorderFor(context),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      AppCopy.text('uif88ce2e9'),
                      style: caption.copyWith(
                        color: AppTokens.mutedTextFor(context),
                      ),
                    ),
                  ),
                  Text(label, style: caption.copyWith(color: tone)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
