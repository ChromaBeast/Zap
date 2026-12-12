import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/shared/services/system/analytics/telemetry_consent.dart';

/// "Help us improve the product" opt-in card on the last onboarding page.
class OnboardingAnalyticsToggle extends StatefulWidget {
  const OnboardingAnalyticsToggle({super.key});

  @override
  State<OnboardingAnalyticsToggle> createState() =>
      _OnboardingAnalyticsToggleState();
}

class _OnboardingAnalyticsToggleState extends State<OnboardingAnalyticsToggle> {
  bool _enabled = TelemetryConsent.isEnabled();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space16,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: AppTokens.cardFor(context),
        borderRadius: BorderRadius.circular(AppTokens.r16),
        border: Border.all(color: AppTokens.subtleBorderFor(context)),
      ),
      child: AppToggle(
        value: _enabled,
        onChanged: (val) {
          setState(() => _enabled = val);
          TelemetryConsent.setEnabled(val);
        },
        label: AppCopy.text('uiAnalyticsTitle'),
        subtitle: AppCopy.text('uiAnalyticsSubtitle'),
      ),
    );
  }
}
