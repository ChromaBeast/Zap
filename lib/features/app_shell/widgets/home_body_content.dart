import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/app_shell/screens/home_screen_warmup_placeholders.dart';
import 'package:zap/features/app_shell/widgets/telemetry_consent_card.dart';
import 'package:zap/features/transfers/shared/widgets/sections/action_buttons_section.dart';
import 'package:zap/features/transfers/shared/widgets/sections/active_transfers_section.dart';
import 'package:zap/features/transfers/shared/widgets/sections/device_picker_section.dart';
import 'package:zap/features/transfers/shared/widgets/sections/past_activity_section.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class HomeBodyContent extends StatelessWidget {
  final bool warmupReady;

  const HomeBodyContent({
    super.key,
    required this.warmupReady,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: _buildContent);

  Widget _buildContent(BuildContext context, BoxConstraints constraints) {
    final width = constraints.maxWidth;

    final leftPane = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Running transfers lead on phones so progress is never below the fold.
        // No placeholder while warming up: on a quiet home this section is
        // usually empty, so a skeleton would only flash and collapse.
        if (!appUsesTwoPaneLayout(width) && warmupReady)
          const ActiveTransfersSection(),
        const TelemetryConsentCard(),
        const AppEntranceStagger(
          delay: Duration(milliseconds: 50),
          child: ActionButtonsSection(),
        ),
        const SizedBox(height: AppTokens.space20),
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
        ],
      ],
    );

    final rightPane = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (appUsesTwoPaneLayout(width))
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
