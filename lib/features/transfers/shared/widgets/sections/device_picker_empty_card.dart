import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';

class DevicePickerEmptyCard extends StatelessWidget {
  const DevicePickerEmptyCard(
      {super.key, this.mode = TransferSendMode.auto, this.onUseRemote});
  final TransferSendMode mode;
  final VoidCallback? onUseRemote;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.space8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'No recipients available',
            style: AppTokens.titleMd.copyWith(
              color: AppTokens.textFor(context),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppTokens.space4),
          Text(
            switch (mode) {
              TransferSendMode.local =>
                'Connect both devices to the same Wi-Fi or hotspot and open Zap. Local mode will not use an internet fallback.',
              TransferSendMode.remote =>
                'Connect both devices to the internet and open Zap. Add a friend or scan their QR code to connect.',
              TransferSendMode.auto =>
                'Open Zap on another device. Use the same Wi-Fi for a local connection, or add a friend to send over the internet.',
            },
            style: AppTokens.bodyMd.copyWith(
              color: AppTokens.mutedTextFor(context),
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          Wrap(
            spacing: AppTokens.space8,
            runSpacing: AppTokens.space8,
            children: [
              AppButton(
                label: 'Scan QR',
                size: AppButtonSize.sm,
                variant: AppButtonVariant.secondary,
                icon: LucideIcons.qr_code,
                onTap: () => Zap.toNamed(AppRoutes.scanQr),
              ),
              if (mode == TransferSendMode.local && onUseRemote != null)
                AppButton(
                    label: 'Use Remote',
                    size: AppButtonSize.sm,
                    variant: AppButtonVariant.ghost,
                    onTap: onUseRemote),
              if (mode != TransferSendMode.local)
                AppButton(
                  label: 'Add friend',
                  size: AppButtonSize.sm,
                  variant: AppButtonVariant.ghost,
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
