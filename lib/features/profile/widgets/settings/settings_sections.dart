import 'package:material_ui/material_ui.dart';
import 'package:zap/features/profile/widgets/settings/account_help_settings_card.dart';
import 'package:zap/features/profile/widgets/settings/appearance_settings_card.dart';
import 'package:zap/features/profile/widgets/settings/notifications_settings_card.dart';
import 'package:zap/features/profile/widgets/settings/privacy_settings_card.dart';
import 'package:zap/features/profile/widgets/settings/transfers_settings_card.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/utils/capability_detector.dart';

/// One labelled group on the Settings screen.
class SettingsSection {
  final String title;
  final IconData icon;
  final Widget card;

  const SettingsSection({
    required this.title,
    required this.icon,
    required this.card,
  });
}

/// The ordered Settings groups shared by the mobile list and desktop nav.
List<SettingsSection> buildSettingsSections() => [
      SettingsSection(
        title: AppCopy.text('ui58fd874f'),
        icon: Icons.swap_vert_rounded,
        card: const TransfersSettingsCard(),
      ),
      if (CapabilityDetector.hasNotificationSupport())
        SettingsSection(
          title: AppCopy.text('ui381d190f'),
          icon: Icons.notifications_none_rounded,
          card: const NotificationsSettingsCard(),
        ),
      SettingsSection(
        title: AppCopy.text('uiSettingsPrivacy'),
        icon: Icons.shield_outlined,
        card: const PrivacySettingsCard(),
      ),
      SettingsSection(
        title: AppCopy.text('ui31018b9f'),
        icon: Icons.palette_outlined,
        card: const AppearanceSettingsCard(),
      ),
      SettingsSection(
        title: AppCopy.text('uiSettingsAccountHelp'),
        icon: Icons.help_outline_rounded,
        card: const AccountHelpSettingsCard(),
      ),
    ];
