import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/models/active_transfer.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/utils/transfer_string_utils.dart';
import 'package:unishare_app/core/widgets/surfaces/app_card.dart';
import 'package:unishare_app/core/widgets/feedback/app_toast.dart';
import 'package:unishare_app/core/services/webrtc/webrtc_manager.dart';
import 'package:unishare_app/core/services/webrtc/models/webrtc_transfer_models.dart';

class TransferProgressItem extends StatelessWidget {
  final ActiveTransfer transfer;

  const TransferProgressItem({
    super.key,
    required this.transfer,
  });

  @override
  Widget build(BuildContext context) {
    return _content(context);
  }

  Widget _content(BuildContext context) {
    final double progress = transfer.progress;
    final String fileName = transfer.fileName;
    final String status = transfer.status;
    final bool isDownload = transfer.isDownload;
    final String? detail = transfer.detail;
    final String? actionLabel = transfer.actionLabel;
    final VoidCallback? action = transfer.action;
    final bool hasDetail = detail != null && detail.trim().isNotEmpty;
    final bool hasAction = actionLabel != null && action != null;
    final statusLower = status.toLowerCase();
    final isTerminal = TransferStringUtils.isTerminalStatus(status);
    final showRtcDebug = statusLower.contains('connecting') ||
        statusLower.contains('waiting') ||
        statusLower.contains('retry') ||
        statusLower.contains('sending') ||
        statusLower.contains('notifying');
    final showIndeterminate = progress <= 0.0 &&
        !isTerminal &&
        (statusLower.contains('waiting') ||
            statusLower.contains('connecting') ||
            statusLower.contains('preparing') ||
            statusLower.contains('notifying') ||
            statusLower.contains('queued') ||
            statusLower.contains('sending') ||
            statusLower.contains('receiving') ||
            statusLower.contains('resuming'));

    final barColor = isDownload ? AppTheme.accentTeal : AppTheme.primaryColor;
    final secondaryText =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5);
    final iconBg = barColor.withValues(alpha: 0.1);
    final icon =
        isDownload ? Icons.file_download_rounded : Icons.file_upload_rounded;
    final webrtc = Get.isRegistered<WebRTCManager>()
        ? Get.find<WebRTCManager>()
        : null;

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: barColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fileName,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      status,
                      style: TextStyle(fontSize: 12, color: secondaryText),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (progress >= 1.0)
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.green.shade600,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.check_rounded,
                      color: Colors.green.shade50, size: 18),
                )
              else
                Text(
                  showIndeterminate ? '...' : '${(progress * 100).toInt()}%',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: barColor,
                  ),
                ),
            ],
          ),
          if (progress < 1.0) ...[
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: showIndeterminate ? null : progress,
                backgroundColor: barColor.withValues(alpha: 0.12),
                valueColor: AlwaysStoppedAnimation<Color>(barColor),
                minHeight: 8,
              ),
            ),
          ],
          if (hasDetail || hasAction) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                if (hasDetail)
                  Expanded(
                    child: Text(
                      detail,
                      style: TextStyle(fontSize: 11, color: secondaryText),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                if (hasAction)
                  TextButton(
                    onPressed: action,
                    child: Text(actionLabel),
                  ),
              ],
            ),
          ],
          if (showRtcDebug && webrtc != null) ...[
            const SizedBox(height: 10),
            Obx(() {
              final conn = webrtc.connectionState.value;
              final ice = webrtc.iceConnectionState.value;
              final gather = webrtc.iceGatheringState.value;
              final dc = webrtc.dataChannelState.value;
              final route = webrtc.currentConnectionRoute;
              final turn = webrtc.currentTurnDiagnostics;
              final parts = <String>[];
              if (conn.isNotEmpty) parts.add('conn=$conn');
              if (ice.isNotEmpty) parts.add('ice=$ice');
              if (gather.isNotEmpty) parts.add('gather=$gather');
              if (dc.isNotEmpty) parts.add('dc=$dc');
              if (route != WebRTCConnectionRoute.unknown) {
                parts.add('route=${route.label}');
              }
              if (parts.isEmpty) return const SizedBox.shrink();
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .surface
                      .withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Theme.of(context).dividerColor.withValues(alpha: 0.6),
                  ),
                ),
                child: Text(
                  turn.isEmpty
                      ? 'RTC: ${parts.join(' | ')}'
                      : 'RTC: ${parts.join(' | ')}\nTURN: $turn',
                  style: TextStyle(
                    fontSize: 10,
                    color: secondaryText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () async {
                  final report =
                      webrtc.buildDebugReport(transferId: transfer.id);
                  await Clipboard.setData(ClipboardData(text: report));
                  AppToast.success('Copied WebRTC debug log');
                },
                icon: const Icon(Icons.copy_all_rounded, size: 16),
                label: const Text('Copy RTC Log'),
                style: TextButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Icon(Icons.lock_rounded, size: 11, color: Colors.green.shade600),
              const SizedBox(width: 4),
              Text(
                'End-to-End Encrypted',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.green.shade600,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

