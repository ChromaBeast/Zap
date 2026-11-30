import 'package:material_ui/material_ui.dart';
import 'package:zap/features/profile/widgets/settings/account_settings_card.dart';
import 'package:zap/features/profile/widgets/settings/appearance_settings_card.dart';
import 'package:zap/features/profile/widgets/settings/connection_settings_card.dart';
import 'package:zap/features/profile/widgets/settings/notifications_settings_card.dart';
import 'package:zap/features/profile/widgets/settings/privacy_settings_card.dart';
import 'package:zap/features/profile/widgets/settings/setup_settings_card.dart';
import 'package:zap/features/profile/widgets/settings/support_settings_card.dart';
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
      SettingsSection(
        title: AppCopy.text('ui9ea4ff9'),
        icon: Icons.route_rounded,
        card: const ConnectionSettingsCard(),
      ),
      SettingsSection(
        title: AppCopy.text('ui31018b9f'),
        icon: Icons.palette_outlined,
        card: const AppearanceSettingsCard(),
      ),
      if (CapabilityDetector.hasNotificationSupport())
        SettingsSection(
          title: AppCopy.text('ui381d190f'),
          icon: Icons.notifications_none_rounded,
          card: const NotificationsSettingsCard(),
        ),
      SettingsSection(
        title: AppCopy.text('uida76db83'),
        icon: Icons.shield_outlined,
        card: const PrivacySettingsCard(),
      ),
      SettingsSection(
        title: AppCopy.text('uifb84c56c'),
        icon: Icons.badge_outlined,
        card: const AccountSettingsCard(),
      ),
      SettingsSection(
        title: AppCopy.text('ui837a3d6'),
        icon: Icons.checklist_rounded,
        card: const SetupSettingsCard(),
      ),
      SettingsSection(
        title: AppCopy.text('ui18916907'),
        icon: Icons.help_outline_rounded,
        card: const SupportSettingsCard(),
      ),
    ];
