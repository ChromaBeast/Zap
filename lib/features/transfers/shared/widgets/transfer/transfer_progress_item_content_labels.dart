part of 'transfer_progress_item.dart';

class _TransferMetricsData {
  const _TransferMetricsData({
    required this.bytesLabel,
    required this.speedLabel,
    required this.etaLabel,
  });

  final String bytesLabel;
  final String speedLabel;
  final String etaLabel;
}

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

String _formatEta(int seconds) {
  if (seconds <= 0) return '';
  if (seconds < 60) return '${seconds}s left';
  final minutes = seconds ~/ 60;
  final remainingSec = seconds % 60;
  if (minutes < 60) {
    return remainingSec == 0
        ? '${minutes}m left'
        : '${minutes}m ${remainingSec}s left';
  }
  final hours = minutes ~/ 60;
  final remainingMin = minutes % 60;
  return remainingMin == 0
      ? '${hours}h left'
      : '${hours}h ${remainingMin}m left';
}

_TransferMetricsData _buildTransferProgressMetrics(ActiveTransfer transfer) {
  final transferred = transfer.transferredBytes;
  final total = transfer.totalBytes;
  final speed = (transfer.averageSpeedBps ?? 0) > 0
      ? transfer.averageSpeedBps
      : transfer.currentSpeedBps;

  final bytesLabel = (transferred != null && total != null && total > 0)
      ? '${_formatBytes(transferred)} / ${_formatBytes(total)}'
      : total != null && total > 0
          ? _formatBytes(total)
          : transfer.phase == TransferUiPhase.transferring
              ? (transfer.isDownload ? 'Receiving…' : 'Sending…')
              : '';

  final speedLabel = transfer.phase == TransferUiPhase.transferring &&
          speed != null &&
          speed > 0
      ? TransferProgressFormatting.speed(speed)
      : '';
  final canEstimate = transfer.phase == TransferUiPhase.transferring &&
      transfer.progress >= 0.03 &&
      transfer.progress < 1.0;
  final etaText =
      canEstimate ? _formatEta(transfer.etaRemaining?.inSeconds ?? 0) : '';

  return _TransferMetricsData(
    bytesLabel: bytesLabel,
    speedLabel: speedLabel,
    etaLabel: etaText.isEmpty ? '' : 'About $etaText',
  );
}

/// Builds a clean subtitle for secondary context or non-transferring phases.
String _buildTransferSubtitle(ActiveTransfer transfer) {
  final direction = transfer.isDownload ? 'Receiving' : 'Sending';
  final phase = transfer.phase;
  final total = transfer.totalBytes;
  final target = transfer.targetLabel;

  if (phase == TransferUiPhase.completed) {
    final action = transfer.isDownload ? 'Received' : 'Sent';
    if (total != null) {
      return '$action  •  ${_formatBytes(total)}';
    }
    return action;
  }

  if (phase == TransferUiPhase.failed) {
    return 'Transfer failed';
  }

  if (phase == TransferUiPhase.cancelled) {
    return 'Cancelled';
  }

  if (phase == TransferUiPhase.waiting && transfer.isDownload) {
    if (target != null && target.trim().isNotEmpty) {
      return 'Waiting for $target to send';
    }
    return 'Waiting for sender';
  }

  String base;
  if (target != null && target.trim().isNotEmpty) {
    base = transfer.isDownload ? 'From $target' : 'To $target';
  } else {
    base = direction;
  }

  if (transfer.routeLabel != null && transfer.routeLabel!.trim().isNotEmpty) {
    return '$base · ${transfer.routeLabel!.trim()}';
  }

  return base;
}
