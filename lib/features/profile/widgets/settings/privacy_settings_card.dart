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
        title: 'Privacy & Discovery',
        subtitle: 'Username search, email visibility, invites & blocked users',
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: PrivacyDiscoverySheet.show,
      ),
    );
  }
}
