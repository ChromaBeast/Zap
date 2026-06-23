part of 'transfer_progress_item.dart';

class _TransferMetricsGrid extends StatelessWidget {
  const _TransferMetricsGrid({
    required this.transfer,
    required this.progressLabel,
    required this.trustLabel,
    required this.routeLabel,
    required this.color,
  });

  final ActiveTransfer transfer;
  final String progressLabel;
  final String trustLabel;
  final String routeLabel;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final speed = transfer.currentSpeedBps ?? transfer.averageSpeedBps;
    final transferred = transfer.transferredBytes;
    final total = transfer.totalBytes;
    final phase = transfer.phase;

    final parts = <String>[];

    // 1. Transferred / Total Size
    if (transferred != null && total != null) {
      if (phase == TransferUiPhase.completed) {
        parts.add(_formatBytes(total));
      } else {
        parts.add('${_formatBytes(transferred)} of ${_formatBytes(total)}');
      }
    } else if (total != null) {
      parts.add(_formatBytes(total));
    }

    // 2. Speed (if active)
    if (phase == TransferUiPhase.transferring && speed != null && speed > 0) {
      parts.add(TransferProgressFormatting.speed(speed));
    }

    // 3. ETA (if active)
    if (phase == TransferUiPhase.transferring && transfer.etaRemaining != null) {
      parts.add('${TransferProgressFormatting.eta(transfer.etaRemaining!.inSeconds)} left');
    }

    // 4. Route & Encryption / Verification
    parts.add(routeLabel);
    parts.add(trustLabel);

    final text = parts.join('  •  ');

    return Row(
      children: [
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ZapTokens.bodyMd.copyWith(
              color: ZapTokens.mutedTextFor(context),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
