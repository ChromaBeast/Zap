import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/shared/state/zap.dart';

class DevicePickerEmptyCard extends StatelessWidget {
  const DevicePickerEmptyCard({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);

    return AppGlassCard(
      blur: 20,
      opacity: isDark ? 0.45 : 0.65,
      padding: const EdgeInsets.all(AppTokens.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Nearby & Friends',
            style: AppTokens.titleMd.copyWith(
              color: AppTokens.textFor(context),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppTokens.space4),
          Text(
            'Open Zap on another device to send files instantly.',
            style: AppTokens.bodyMd.copyWith(
              color: AppTokens.mutedTextFor(context),
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          Row(
            children: [
              AppButton(
                label: 'Scan QR',
                size: AppButtonSize.sm,
                variant: AppButtonVariant.secondary,
                icon: LucideIcons.qr_code,
                onTap: () => Zap.toNamed(AppRoutes.scanQr),
              ),
              const SizedBox(width: AppTokens.space8),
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
