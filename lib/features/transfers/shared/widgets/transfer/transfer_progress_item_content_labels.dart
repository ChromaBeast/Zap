part of 'transfer_progress_item.dart';

String _formatBytes(int bytes) {
  final abs = bytes.abs();
  if (abs >= 1024 * 1024 * 1024) {
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
  if (abs >= 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
  if (abs >= 1024) {
    return '${(bytes / 1024).toStringAsFixed(0)} KB';
  }
  return '$bytes B';
}

/// Builds a clean, human-readable subtitle for a transfer card.
/// Max 2 segments — direction + progress info (speed/ETA or size ratio).
/// All internal route/protocol labels are stripped from user-visible output.
String _buildTransferSubtitle(ActiveTransfer transfer) {
  final direction = transfer.isDownload ? 'Receiving' : 'Sending';
  final phase = transfer.phase;
  final speed = transfer.currentSpeedBps ?? transfer.averageSpeedBps;
  final transferred = transfer.transferredBytes;
  final total = transfer.totalBytes;

  if (phase == TransferUiPhase.completed && total != null) {
    return '$direction  •  ${_formatBytes(total)}';
  }

  if (phase == TransferUiPhase.transferring) {
    // Prefer ETA + speed if available.
    if (speed != null && speed > 0 && transfer.etaRemaining != null) {
      final eta = transfer.etaRemaining!.inSeconds;
      return '$direction  •  ${TransferProgressFormatting.speed(speed)}'
          ' · ${TransferProgressFormatting.eta(eta)} left';
    }
    // Fallback to size progress.
    if (transferred != null && total != null) {
      return '$direction  •  '
          '${_formatBytes(transferred)} of ${_formatBytes(total)}';
    }
    if (speed != null && speed > 0) {
      return '$direction  •  ${TransferProgressFormatting.speed(speed)}';
    }
  }

  return direction;
}
