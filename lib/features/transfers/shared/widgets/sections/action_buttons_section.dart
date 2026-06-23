import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/zap_tokens.dart';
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
        icon: LucideIcons.cloud_upload,
        label: 'Send Files',
        onTap: _beginSendFlow,
        color: ZapTokens.signalPurple,
      ),
      _ActionTileData(
        icon: LucideIcons.cloud_download,
        label: 'Receive',
        onTap: () => Zap.toNamed(AppRoutes.showQr),
        color: ZapTokens.signalBlue,
      ),
      _ActionTileData(
        icon: LucideIcons.scan,
        label: 'Scan QR',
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
            child: ZapCard(
              onTap: item.onTap,
              padding: const EdgeInsets.symmetric(
                vertical: ZapTokens.space12,
                horizontal: ZapTokens.space4,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: ZapTokens.elevatedFor(context),
                      shape: BoxShape.circle,
                      boxShadow: ZapTokens.glow(item.color, 12),
                    ),
                    child: Icon(
                      item.icon,
                      color: item.color,
                      size: 22,
                    ),
                  ),
                  const SizedBox(height: ZapTokens.space8),
                  Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ZapTokens.titleMd.copyWith(
                      color: ZapTokens.textFor(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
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
  final VoidCallback onTap;
  final Color color;

  _ActionTileData({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.color,
  });
}
