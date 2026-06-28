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

String _buildTransferSubtitle(ActiveTransfer transfer) {
  final direction = transfer.isDownload ? 'Receiving' : 'Sending';
  
  final speed = transfer.currentSpeedBps ?? transfer.averageSpeedBps;
  final transferred = transfer.transferredBytes;
  final total = transfer.totalBytes;
  final phase = transfer.phase;
  
  // Resolve connection type (LAN, WebRTC, etc)
  final detail = (transfer.detail ?? transfer.status).toLowerCase();
  final String route;
  if (detail.contains('lan')) {
    route = 'LAN';
  } else if (detail.contains('nearby') || detail.contains('local')) {
    route = 'Nearby';
  } else if (detail.contains('friend')) {
    route = 'Relay';
  } else if (detail.contains('remote') || detail.contains('web')) {
    route = 'Remote';
  } else {
    route = transfer.isDownload ? 'Incoming' : 'Direct';
  }

  final parts = <String>[
    '$direction • $route',
  ];
  
  if (transferred != null && total != null) {
    if (phase == TransferUiPhase.completed) {
      parts.add(_formatBytes(total));
    } else {
      parts.add('${_formatBytes(transferred)} / ${_formatBytes(total)}');
    }
  }
  
  if (phase == TransferUiPhase.transferring && speed != null && speed > 0) {
    parts.add(TransferProgressFormatting.speed(speed));
  }
  
  if (phase == TransferUiPhase.transferring && transfer.etaRemaining != null) {
    parts.add('${TransferProgressFormatting.eta(transfer.etaRemaining!.inSeconds)} left');
  }

  return parts.join('  •  ');
}
