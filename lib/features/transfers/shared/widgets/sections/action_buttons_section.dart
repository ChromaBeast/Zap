import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_tokens.dart';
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
        color: AppTokens.signalPurple,
      ),
      _ActionTileData(
        icon: LucideIcons.cloud_download,
        label: 'Receive',
        sub: 'Show QR code',
        onTap: () => Zap.toNamed(AppRoutes.showQr),
        color: AppTokens.signalBlue,
      ),
      _ActionTileData(
        icon: LucideIcons.scan,
        label: 'Scan QR',
        sub: 'Scan to connect',
        onTap: () => Zap.toNamed(AppRoutes.scanQr),
        color: AppTokens.signalGreen,
      ),
    ];

    return Row(
      children: items.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              left: index == 0 ? 0 : 8,
              right: index == items.length - 1 ? 0 : 8,
            ),
            child: _GlassActionCard(
              icon: item.icon,
              color: item.color,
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

class _GlassActionCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String sub;
  final VoidCallback onTap;

  const _GlassActionCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.sub,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: AppGlassCard(
        blur: 20,
        opacity: isDark ? 0.45 : 0.65,
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: AppTokens.bodyMd.copyWith(
                fontWeight: FontWeight.w800,
                color: AppTokens.textFor(context),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              sub,
              style: AppTokens.label.copyWith(
                color: AppTokens.mutedTextFor(context),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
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
