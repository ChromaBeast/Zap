part of 'transfer_progress_item.dart';

String _buildTransferRouteLabel(ActiveTransfer transfer) {
  final detail = (transfer.detail ?? transfer.status).toLowerCase();
  if (detail.contains('lan')) return 'LAN Direct';
  if (detail.contains('nearby') || detail.contains('local')) return 'Nearby';
  if (detail.contains('friend')) return 'Friend Relay';
  if (detail.contains('remote') || detail.contains('web')) return 'Remote';
  return transfer.isDownload ? 'Incoming' : 'Direct';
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


String _buildTransferSubtitle(ActiveTransfer transfer) {
  final target = transfer.targetLabel ?? 'device';
  final direction = transfer.isDownload ? 'Receiving from' : 'Sending to';
  final parts = <String>[
    '$direction $target',
    if (transfer.batchCount != null && transfer.batchCount! > 1)
      'Item ${transfer.batchIndex ?? 1} of ${transfer.batchCount}',
    if (transfer.queuePosition != null && transfer.queuePosition! > 0)
      'Queue position ${transfer.queuePosition}',
  ];
  return parts.join('  •  ');
}
