import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_entrance_stagger.dart';
import 'package:zap/features/app_shell/screens/home_screen_warmup_placeholders.dart';
import 'package:zap/features/app_shell/widgets/clipboard_send_card.dart';
import 'package:zap/features/app_shell/widgets/first_transfer_card.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/shared/widgets/discovery/discovery_mode_banner.dart';
import 'package:zap/features/transfers/shared/widgets/discovery/discovery_mode_selector.dart';
import 'package:zap/features/transfers/shared/widgets/sections/action_buttons_section.dart';
import 'package:zap/features/transfers/shared/widgets/sections/active_transfers_section.dart';
import 'package:zap/features/transfers/shared/widgets/sections/device_picker_section.dart';
import 'package:zap/features/transfers/shared/widgets/sections/past_activity_section.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class HomeBodyContent extends StatelessWidget {
  final bool warmupReady;
  final String? clipboardText;
  final VoidCallback onDismissClipboard;

  const HomeBodyContent({
    super.key,
    required this.warmupReady,
    required this.clipboardText,
    required this.onDismissClipboard,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final historyController = Zap.maybeFind<HistoryFeatureState>();
    final showFirstTransferCard = historyController == null ||
        historyController.recentActivityEntries(limit: 1).isEmpty;

    final leftPane = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showFirstTransferCard) ...[
          const AppEntranceStagger(
            delay: Duration.zero,
            child: FirstTransferCard(),
          ),
          const SizedBox(height: AppTokens.space16),
        ],
        if (clipboardText != null) ...[
          AppEntranceStagger(
            delay: const Duration(milliseconds: 50),
            child: ClipboardSendCard(
              text: clipboardText!,
              onDismiss: onDismissClipboard,
            ),
          ),
          const SizedBox(height: AppTokens.space16),
        ],
        const AppEntranceStagger(
          delay: Duration(milliseconds: 100),
          child: ActionButtonsSection(),
        ),
        const SizedBox(height: AppTokens.space16),
        const AppEntranceStagger(
          delay: Duration(milliseconds: 125),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DiscoveryModeSelector(),
              DiscoveryModeBanner(),
            ],
          ),
        ),
        const SizedBox(height: AppTokens.space24),
        if (warmupReady) ...[
          const AppEntranceStagger(
            delay: Duration(milliseconds: 150),
            child: DevicePickerSection(),
          ),
        ] else ...[
          const AppEntranceStagger(
            delay: Duration(milliseconds: 150),
            child: HomeWarmupSectionStack(),
          ),
          const SizedBox(height: AppTokens.space24),
        ],
      ],
    );

    final rightPane = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppEntranceStagger(
          delay: const Duration(milliseconds: 200),
          child: warmupReady
              ? const ActiveTransfersSection()
              : const ActiveTransfersSection(isLoading: true),
        ),
        const AppEntranceStagger(
          delay: Duration(milliseconds: 250),
          child: PastActivitySection(),
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(0, AppTokens.space8, 0, 0),
      child: appUsesTwoPaneLayout(width)
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 11, child: leftPane),
                const SizedBox(width: AppTokens.space24),
                Expanded(
                  flex: 9,
                  child: Padding(
                    padding: const EdgeInsets.only(top: AppTokens.space24),
                    child: rightPane,
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                leftPane,
                const SizedBox(height: AppTokens.space16),
                rightPane,
              ],
            ),
    );
  }
}
