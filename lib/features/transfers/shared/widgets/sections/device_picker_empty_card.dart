import 'package:zap/l10n/app_copy.dart';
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
            AppCopy.text('ui4e66f4c5'),
            style: AppTokens.titleMd.copyWith(
              color: AppTokens.textFor(context),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppTokens.space4),
          Text(
            switch (mode) {
              TransferSendMode.local => AppCopy.text('ui18f82bd3'),
              TransferSendMode.remote => AppCopy.text('uid3ffc33f'),
              TransferSendMode.auto => AppCopy.text('ui76d1b7d7'),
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
                label: AppCopy.text('ui334aaf1b'),
                size: AppButtonSize.sm,
                variant: AppButtonVariant.secondary,
                icon: LucideIcons.qr_code,
                onTap: () => Zap.toNamed(AppRoutes.scanQr),
              ),
              if (mode == TransferSendMode.local && onUseRemote != null)
                AppButton(
                    label: AppCopy.text('ui37c9f0fa'),
                    size: AppButtonSize.sm,
                    variant: AppButtonVariant.ghost,
                    onTap: onUseRemote),
              if (mode != TransferSendMode.local)
                AppButton(
                  label: AppCopy.text('ui6a7bbb34'),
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
