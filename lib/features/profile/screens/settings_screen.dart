import 'package:flutter/material.dart';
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
      appBar: const AppAppBar(
        titleText: 'Settings',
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
                  const AppSectionHeader(title: 'Transfers', dim: true),
                  const SizedBox(height: AppTokens.space8),
                  const TransfersSettingsCard(),
                  const SizedBox(height: AppTokens.space24),
                  const AppSectionHeader(title: 'Connection', dim: true),
                  const SizedBox(height: AppTokens.space8),
                  const ConnectionSettingsCard(),
                  const SizedBox(height: AppTokens.space24),
                  const AppSectionHeader(title: 'Appearance', dim: true),
                  const SizedBox(height: AppTokens.space8),
                  const AppearanceSettingsCard(),
                  const SizedBox(height: AppTokens.space24),
                  const AppSectionHeader(title: 'Notifications', dim: true),
                  const SizedBox(height: AppTokens.space8),
                  const NotificationsSettingsCard(),
                  const SizedBox(height: AppTokens.space24),
                  const AppSectionHeader(
                    title: 'Privacy & Discovery',
                    dim: true,
                  ),
                  const SizedBox(height: AppTokens.space8),
                  const PrivacySettingsCard(),
                  const SizedBox(height: AppTokens.space24),
                  const AppSectionHeader(
                    title: 'Account & Security',
                    dim: true,
                  ),
                  const SizedBox(height: AppTokens.space8),
                  const AccountSettingsCard(),
                  const SizedBox(height: AppTokens.space24),
                  const AppSectionHeader(title: 'Setup', dim: true),
                  const SizedBox(height: AppTokens.space8),
                  const SetupSettingsCard(),
                  const SizedBox(height: AppTokens.space24),
                  const AppSectionHeader(title: 'Support & About', dim: true),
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
