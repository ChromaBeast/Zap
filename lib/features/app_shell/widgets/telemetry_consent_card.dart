import 'dart:async';

import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/utils/support_actions.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/services/system/analytics/telemetry_consent.dart';

/// One-time, non-blocking ask for usage data, shown on Home to people who
/// finished onboarding before it had its own toggle. Either answer (or the
/// first showing) records [TelemetryConsent.promptedKey], so it never
/// returns; collection stays off unless they tap Allow.
class TelemetryConsentCard extends ConsumerStatefulWidget {
  const TelemetryConsentCard({super.key});

  @override
  ConsumerState<TelemetryConsentCard> createState() =>
      _TelemetryConsentCardState();
}

class _TelemetryConsentCardState extends ConsumerState<TelemetryConsentCard> {
  late bool _visible = TelemetryConsent.shouldPrompt(
    onboardingCompleted: ref.read(onboardingServiceProvider).isCompleted.value,
  );

  @override
  void initState() {
    super.initState();
    // Shown once: leaving Home without answering still counts as asked.
    if (_visible) unawaited(TelemetryConsent.markPrompted());
  }

  void _answer(bool allow) {
    setState(() => _visible = false);
    if (allow) unawaited(TelemetryConsent.setEnabled(true));
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.space16),
      child: AppCard(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(LucideIcons.chart_bar,
                  size: 20, color: AppTokens.brandFor(context)),
              const SizedBox(width: AppTokens.space8),
              Expanded(
                child: Text(
                  AppCopy.text('uiShareUsageDataTitle'),
                  style: AppTokens.titleMd
                      .copyWith(color: AppTokens.textFor(context)),
                ),
              ),
            ]),
            const SizedBox(height: AppTokens.space8),
            Text(
              AppCopy.text('uiShareUsageDataBody'),
              style: AppTokens.body
                  .copyWith(color: AppTokens.mutedTextFor(context)),
            ),
            TextButton(
              onPressed: SupportActions.openPrivacyPolicy,
              child: Text(AppCopy.text('ui37cb16ff')),
            ),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: AppTokens.space8,
              runSpacing: AppTokens.space8,
              children: [
                AppButton(
                  label: AppCopy.text('uiNotNow'),
                  variant: AppButtonVariant.secondary,
                  compact: true,
                  onTap: () => _answer(false),
                ),
                AppButton(
                  label: AppCopy.text('uiAllow'),
                  compact: true,
                  onTap: () => _answer(true),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
