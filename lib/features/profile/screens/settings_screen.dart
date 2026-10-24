import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/shared/utils/capability_detector.dart';
import 'package:zap/features/profile/widgets/settings/desktop_settings_card.dart';
import 'package:zap/features/profile/widgets/settings/desktop_update_settings_card.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/widgets/settings/account_settings_card.dart';
import 'package:zap/features/profile/widgets/settings/appearance_settings_card.dart';
import 'package:zap/features/profile/widgets/settings/connection_settings_card.dart';
import 'package:zap/features/profile/widgets/settings/notifications_settings_card.dart';
import 'package:zap/features/profile/widgets/settings/privacy_settings_card.dart';
import 'package:zap/features/profile/widgets/settings/setup_settings_card.dart';
import 'package:zap/features/profile/widgets/settings/support_settings_card.dart';
import 'package:zap/features/profile/widgets/settings/transfers_settings_card.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      ambient: AmbientMode.breathe,
      ambientColor: AppTokens.signalBlue,
      padding: EdgeInsets.zero,
      appBar: AppAppBar(
        titleText: AppCopy.text('ui4b058728'),
      ),
      body: ResponsiveContent(
        padding: EdgeInsets.zero,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space16,
                vertical: AppTokens.space16,
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  if (CapabilityDetector.hasNativeUpdateSupport()) ...[
                    const DesktopSettingsCard(),
                    const DesktopUpdateSettingsCard(),
                  ],
                  AppSectionHeader(
                      title: AppCopy.text('ui58fd874f'), dim: true),
                  const SizedBox(height: AppTokens.space8),
                  const TransfersSettingsCard(),
                  const SizedBox(height: AppTokens.space24),
                  AppSectionHeader(title: AppCopy.text('ui9ea4ff9'), dim: true),
                  const SizedBox(height: AppTokens.space8),
                  const ConnectionSettingsCard(),
                  const SizedBox(height: AppTokens.space24),
                  AppSectionHeader(
                      title: AppCopy.text('ui31018b9f'), dim: true),
                  const SizedBox(height: AppTokens.space8),
                  const AppearanceSettingsCard(),
                  const SizedBox(height: AppTokens.space24),
                  if (CapabilityDetector.hasNotificationSupport()) ...[
                    AppSectionHeader(
                        title: AppCopy.text('ui381d190f'), dim: true),
                    const SizedBox(height: AppTokens.space8),
                    const NotificationsSettingsCard(),
                    const SizedBox(height: AppTokens.space24),
                  ],
                  AppSectionHeader(
                    title: AppCopy.text('uida76db83'),
                    dim: true,
                  ),
                  const SizedBox(height: AppTokens.space8),
                  const PrivacySettingsCard(),
                  const SizedBox(height: AppTokens.space24),
                  AppSectionHeader(
                    title: AppCopy.text('uifb84c56c'),
                    dim: true,
                  ),
                  const SizedBox(height: AppTokens.space8),
                  const AccountSettingsCard(),
                  const SizedBox(height: AppTokens.space24),
                  AppSectionHeader(title: AppCopy.text('ui837a3d6'), dim: true),
                  const SizedBox(height: AppTokens.space8),
                  const SetupSettingsCard(),
                  const SizedBox(height: AppTokens.space24),
                  AppSectionHeader(
                      title: AppCopy.text('ui18916907'), dim: true),
                  const SizedBox(height: AppTokens.space8),
                  const SupportSettingsCard(),
                  const SizedBox(height: AppTokens.space40),
                  const Center(
                    child: AppVersionLabel(),
                  ),
                  const SizedBox(height: AppTokens.space48),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
