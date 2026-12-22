import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/widgets/settings/settings_hairline_divider.dart';
import 'package:zap/features/profile/widgets/sheets/privacy_discovery_sheet.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/services/system/analytics/telemetry_consent.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class PrivacySettingsCard extends StatefulWidget {
  const PrivacySettingsCard({super.key});

  @override
  State<PrivacySettingsCard> createState() => _PrivacySettingsCardState();
}

class _PrivacySettingsCardState extends State<PrivacySettingsCard> {
  late bool _helpImprove = TelemetryConsent.isEnabled();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.space4),
      child: Column(
        children: [
          AppSettingsTile(
            icon: LucideIcons.shield,
            title: AppCopy.text('uida76db83'),
            subtitle: AppCopy.text('uib9d1cbf9'),
            trailing: const AppSettingsChevron(),
            onTap: PrivacyDiscoverySheet.show,
          ),
          const SettingsHairlineDivider(),
          // The whole row toggles, like the other switch rows in Settings.
          AppSettingsTile.toggle(
            icon: LucideIcons.chart_bar,
            title: AppCopy.text('uiAnalyticsTitle'),
            subtitle: AppCopy.text('uiAnalyticsSubtitle'),
            value: _helpImprove,
            onChanged: (val) {
              setState(() => _helpImprove = val);
              TelemetryConsent.setEnabled(val);
            },
          ),
        ],
      ),
    );
  }
}
