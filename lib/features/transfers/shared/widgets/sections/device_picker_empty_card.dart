import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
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

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.space8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.radar, size: 16, color: muted),
              const SizedBox(width: AppTokens.space8),
              Expanded(
                child: Text(
                  AppCopy.text('uie99bd022'),
                  style: AppTokens.titleMd.copyWith(
                    color: AppTokens.textFor(context),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space4),
          Text(
            switch (mode) {
              TransferSendMode.local => AppCopy.text('uife31b3f8'),
              TransferSendMode.remote => AppCopy.text('ui13820c38'),
              TransferSendMode.auto => AppCopy.text('uie3f24339'),
            },
            style: AppTokens.bodyMd.copyWith(color: muted),
          ),
          const SizedBox(height: AppTokens.space16),
          Wrap(
            spacing: AppTokens.space8,
            runSpacing: AppTokens.space8,
            children: [
              if (canScan)
                AppButton(
                  label: AppCopy.text('ui334aaf1b'),
                  size: AppButtonSize.sm,
                  variant: AppButtonVariant.primary,
                  icon: LucideIcons.qr_code,
                  onTap: () => Zap.toNamed(AppRoutes.scanQr),
                ),
              if (mode == TransferSendMode.local && onUseRemote != null)
                AppButton(
                    label: AppCopy.text('ui4b91d34b'),
                    size: AppButtonSize.sm,
                    variant: AppButtonVariant.ghost,
                    icon: LucideIcons.globe,
                    onTap: onUseRemote),
              if (mode != TransferSendMode.local)
                AppButton(
                  label: AppCopy.text('ui6a7bbb34'),
                  size: AppButtonSize.sm,
                  variant: canScan
                      ? AppButtonVariant.ghost
                      : AppButtonVariant.primary,
                  icon: LucideIcons.user_plus,
                  onTap: () => Zap.toNamed(AppRoutes.addFriend),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
