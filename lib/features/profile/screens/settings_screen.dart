import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'settings_screen_cards.dart';
import 'settings_screen_cards_2.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ZapScaffold(
      ambient: AmbientMode.none,
      padding: EdgeInsets.zero,
      appBar: const ZapAppBar(
        titleText: 'Settings',
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(
              horizontal: ZapTokens.space16,
              vertical: ZapTokens.space16,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const ZapSectionHeader(title: 'Transfers', dim: true),
                const SizedBox(height: ZapTokens.space8),
                const TransfersSettingsCard(),
                const SizedBox(height: ZapTokens.space24),
                const ZapSectionHeader(title: 'Connection', dim: true),
                const SizedBox(height: ZapTokens.space8),
                const ConnectionSettingsCard(),
                const SizedBox(height: ZapTokens.space24),
                const ZapSectionHeader(title: 'Appearance', dim: true),
                const SizedBox(height: ZapTokens.space8),
                const AppearanceSettingsCard(),
                const SizedBox(height: ZapTokens.space24),
                const ZapSectionHeader(title: 'Notifications', dim: true),
                const SizedBox(height: ZapTokens.space8),
                const NotificationsSettingsCard(),
                const SizedBox(height: ZapTokens.space24),
                const ZapSectionHeader(title: 'Setup', dim: true),
                const SizedBox(height: ZapTokens.space8),
                const SetupSettingsCard(),
                const SizedBox(height: ZapTokens.space40),
                Center(
                  child: Text(
                    'Zap v2.0.0',
                    style: ZapTokens.label.copyWith(
                      color: ZapTokens.inkTertiary,
                    ),
                  ),
                ),
                const SizedBox(height: ZapTokens.space48),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
