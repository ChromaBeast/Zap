import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/widgets/settings/settings_hairline_divider.dart';
import 'package:zap/features/profile/widgets/sheets/privacy_discovery_sheet.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_performance_reporting_service.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/services/system/analytics/analytics_service.dart';
import 'package:zap/shared/state/zap.dart';

class PrivacySettingsCard extends StatefulWidget {
  const PrivacySettingsCard({super.key});

  @override
  State<PrivacySettingsCard> createState() => _PrivacySettingsCardState();
}

class _PrivacySettingsCardState extends State<PrivacySettingsCard> {
  late bool _helpImprove = TransferPerformanceReportingService.isEnabled();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.space4),
      child: Column(
        children: [
          AppSettingsTile(
            icon: Icons.shield_outlined,
            title: AppCopy.text('uida76db83'),
            subtitle: AppCopy.text('uib9d1cbf9'),
            trailing: const AppSettingsChevron(),
            onTap: PrivacyDiscoverySheet.show,
          ),
          const SettingsHairlineDivider(),
          AppSettingsTile(
            icon: Icons.analytics_outlined,
            title: 'Help us improve the product',
            subtitle: 'Share anonymous connection and performance data',
            trailing: AppToggle(
              value: _helpImprove,
              onChanged: (val) {
                setState(() => _helpImprove = val);
                TransferPerformanceReportingService.setEnabled(val);
                if (Zap.isRegistered<AnalyticsService>()) {
                  AnalyticsService.to.setCollectionEnabled(val);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
