import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/app_shell/screens/home_screen_warmup_placeholders.dart';
import 'package:zap/features/app_shell/widgets/clipboard_send_card.dart';
import 'package:zap/features/transfers/shared/widgets/sections/action_buttons_section.dart';
import 'package:zap/features/transfers/shared/widgets/sections/active_transfers_section.dart';
import 'package:zap/features/transfers/shared/widgets/sections/device_picker_section.dart';
import 'package:zap/features/transfers/shared/widgets/sections/past_activity_section.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class HomeBodyContent extends StatelessWidget {
  final bool warmupReady;
  final String? clipboardText;
  final VoidCallback onDismissClipboard;
  final VoidCallback onPasteClipboard;

  const HomeBodyContent({
    super.key,
    required this.warmupReady,
    required this.clipboardText,
    required this.onDismissClipboard,
    required this.onPasteClipboard,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: _buildContent);

  Widget _buildContent(BuildContext context, BoxConstraints constraints) {
    final width = constraints.maxWidth;

    final leftPane = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppEntranceStagger(
          delay: Duration(milliseconds: 50),
          child: ActionButtonsSection(),
        ),
        const SizedBox(height: AppTokens.space16),
        if (clipboardText != null) ...[
          AppEntranceStagger(
            delay: const Duration(milliseconds: 50),
            child: ClipboardSendCard(
              text: clipboardText!,
              onDismiss: onDismissClipboard,
            ),
          ),
          const SizedBox(height: AppTokens.space16),
        ] else ...[
          Align(
            alignment: Alignment.centerRight,
            child: AppButton(
              onTap: onPasteClipboard,
              icon: Icons.content_paste_go_rounded,
              label: AppCopy.text('ui27ad7c16'),
              variant: AppButtonVariant.ghost,
              size: AppButtonSize.sm,
            ),
          ),
        ],
        const SizedBox(height: AppTokens.space20),
        if (!appUsesTwoPaneLayout(width))
          warmupReady
              ? const ActiveTransfersSection()
              : const ActiveTransfersSection(isLoading: true),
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
          const SizedBox(height: AppTokens.space20),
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
