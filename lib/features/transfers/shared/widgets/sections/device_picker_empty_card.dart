import 'package:zap/l10n/app_copy.dart';
import 'package:zap/features/transfers/shared/widgets/sections/hotspot_help_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/shared/widgets/common/home_icon_tile.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/capability_detector.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';

/// Shown while no recipient is reachable: discovery keeps running, so this
/// reads as "still looking" with one clear next step rather than a dead end.
class DevicePickerEmptyCard extends StatelessWidget {
  const DevicePickerEmptyCard(
      {super.key, this.mode = TransferSendMode.auto, this.onUseRemote});
  final TransferSendMode mode;
  final VoidCallback? onUseRemote;

  @override
  Widget build(BuildContext context) {
    final canScan = CapabilityDetector.hasCameraSupport();
    final muted = AppTokens.mutedTextFor(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTokens.space20),
      decoration: BoxDecoration(
        color: AppTokens.cardFor(context),
        borderRadius: BorderRadius.circular(AppTokens.r20),
        border: Border.all(color: AppTokens.subtleBorderFor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HomeIconTile(icon: LucideIcons.radar, size: 48),
          const SizedBox(height: AppTokens.space12),
          Text(
            AppCopy.text(mode == TransferSendMode.remote
                ? 'uiPickerNoOneYet'
                : 'uie99bd022'),
            style: AppTokens.titleLg.copyWith(
              color: AppTokens.textFor(context),
            ),
          ),
          const SizedBox(height: AppTokens.space4),
          Text(
            switch (mode) {
              TransferSendMode.local => AppCopy.text('uife31b3f8'),
              TransferSendMode.remote => AppCopy.text('ui13820c38'),
              TransferSendMode.auto => AppCopy.text('uie3f24339'),
            },
            style: AppTokens.body.copyWith(color: muted, height: 1.5),
          ),
          const SizedBox(height: AppTokens.space20),
          Wrap(
            spacing: 10,
            runSpacing: AppTokens.space8,
            children: [
              if (canScan)
                AppButton(
                  label: AppCopy.text('ui334aaf1b'),
                  size: AppButtonSize.md,
                  variant: AppButtonVariant.primary,
                  icon: LucideIcons.qr_code,
                  onTap: () => Zap.toNamed(AppRoutes.scanQr),
                ),
              if (mode == TransferSendMode.local && onUseRemote != null)
                AppButton(
                    label: AppCopy.text('ui4b91d34b'),
                    size: AppButtonSize.md,
                    variant: AppButtonVariant.secondary,
                    icon: LucideIcons.globe,
                    onTap: onUseRemote),
              if (mode != TransferSendMode.local)
                AppButton(
                  label: AppCopy.text('ui6a7bbb34'),
                  size: AppButtonSize.md,
                  variant: canScan
                      ? AppButtonVariant.secondary
                      : AppButtonVariant.primary,
                  icon: LucideIcons.user_plus,
                  onTap: () => Zap.toNamed(AppRoutes.addFriend),
                ),
              if (mode != TransferSendMode.remote)
                AppButton(
                  label: AppCopy.text('uiHotspotHelpLink'),
                  size: AppButtonSize.md,
                  variant: AppButtonVariant.ghost,
                  icon: LucideIcons.wifi_off,
                  onTap: showHotspotHelpSheet,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
