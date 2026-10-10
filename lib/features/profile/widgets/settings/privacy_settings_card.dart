import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/widgets/sheets/privacy_discovery_sheet.dart';

class PrivacySettingsCard extends StatelessWidget {
  const PrivacySettingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      elevated: true,
      padding: EdgeInsets.zero,
      child: AppSettingsTile(
        icon: Icons.shield_outlined,
        title: AppCopy.text('uida76db83'),
        subtitle: AppCopy.text('uib9d1cbf9'),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: PrivacyDiscoverySheet.show,
      ),
    );
  }
}
