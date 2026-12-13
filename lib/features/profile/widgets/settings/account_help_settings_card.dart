import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/widgets/settings/account_settings_tiles.dart';
import 'package:zap/features/profile/widgets/settings/settings_hairline_divider.dart';
import 'package:zap/features/profile/widgets/settings/setup_settings_tile.dart';
import 'package:zap/features/profile/widgets/settings/support_settings_tiles.dart';

/// The Account & help group: setup checklist, support and About, then the
/// account rows.
class AccountHelpSettingsCard extends StatelessWidget {
  const AccountHelpSettingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      padding: EdgeInsets.symmetric(vertical: AppTokens.space4),
      child: Column(
        children: [
          SetupSettingsTile(),
          SettingsHairlineDivider(),
          SupportSettingsTiles(),
          SettingsHairlineDivider(),
          AccountSettingsTiles(),
        ],
      ),
    );
  }
}
