import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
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
        icon: LucideIcons.cloud_upload,
        label: 'Send Files',
        sub: 'Share anything',
        onTap: _beginSendFlow,
        color: ZapTokens.signalPurple,
      ),
      _ActionTileData(
        icon: LucideIcons.cloud_download,
        label: 'Receive',
        sub: 'Show QR code',
        onTap: () => Zap.toNamed(AppRoutes.showQr),
        color: ZapTokens.signalBlue,
      ),
      _ActionTileData(
        icon: LucideIcons.scan,
        label: 'Scan QR',
        sub: 'Scan to connect',
        onTap: () => Zap.toNamed(AppRoutes.scanQr),
        color: ZapTokens.signalGreen,
      ),
    ];

    return Row(
      children: items.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              left: index == 0 ? 0 : 6,
              right: index == items.length - 1 ? 0 : 6,
            ),
            child: ZapActionCard(
              icon: item.icon,
              iconColor: item.color,
              iconBg: item.color.withValues(alpha: 0.12),
              label: item.label,
              sub: item.sub,
              onTap: item.onTap,
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ActionTileData {
  final IconData icon;
  final String label;
  final String sub;
  final VoidCallback onTap;
  final Color color;

  _ActionTileData({
    required this.icon,
    required this.label,
    required this.sub,
    required this.onTap,
    required this.color,
  });
}
