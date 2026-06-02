import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/theme/app_text_styles.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';

class ActionButtonsSection extends StatelessWidget {
  const ActionButtonsSection({super.key});

  Future<void> _beginSendFlow() async {
    final controller = Zap.maybeFind<RemoteShareWorkflow>(
      from: 'ActionButtonsSection._beginSendFlow',
    );
    if (controller == null) return;
    await controller.beginUnifiedSendFlow();
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      _ActionTileData(
        icon: LucideIcons.uploadCloud,
        label: 'Send Files',
        onTap: _beginSendFlow,
      ),
      _ActionTileData(
        icon: LucideIcons.downloadCloud,
        label: 'Receive',
        onTap: () => Zap.toNamed(AppRoutes.showQr),
      ),
      _ActionTileData(
        icon: LucideIcons.qrCode,
        label: 'Share via QR',
        onTap: () => Zap.toNamed(AppRoutes.showQr),
      ),
      _ActionTileData(
        icon: LucideIcons.scan,
        label: 'Scan QR',
        onTap: () => Zap.toNamed(AppRoutes.scanQr),
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        childAspectRatio: 1.3,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return ZapCard(
          onTap: item.onTap,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  item.icon,
                  color: AppColors.primary,
                  size: 28,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                item.label,
                style: AppTextStyles.titleMedium.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ActionTileData {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  _ActionTileData({
    required this.icon,
    required this.label,
    required this.onTap,
  });
}
