part of '../remote_share_controller.dart';

mixin _RemoteShareTransferMixin on _RemoteShareStateMixin {
  @override
  void _addTransfer(Map<String, dynamic> transfer) {
    while (_activeRemoteTransfers.length >= _maxTransfers) {
      final oldest = _activeRemoteTransfers.first;
      final id = oldest['id'] as String?;
      if (id != null) {
        _transferCleanupTimers[id]?.cancel();
        _transferCleanupTimers.remove(id);
      }
      _activeRemoteTransfers.removeAt(0);
    }
    _activeRemoteTransfers.add(transfer);
    final transferId = transfer['id'] as String?;
    if (transferId != null) {
      final status = transfer['status'] as String?;
      Get.log('RemoteShareTransfer: added'
          ' id=$transferId'
          ' file=${transfer['fileName']}'
          ' status=$status'
          ' isDownload=${transfer['isDownload']}');
      _telemetry.event(transferId, 'ui_transfer_added', data: {
        if (status != null) 'status': status,
        if (transfer['fileName'] != null) 'fileName': transfer['fileName'],
        if (transfer['isDownload'] != null)
          'isDownload': transfer['isDownload'],
      });
    }
  }

  @override
  void _updateTransfer(String transferId,
      {String? status, double? progress, String? detail}) {
    final idx = _activeRemoteTransfers.indexWhere((t) => t['id'] == transferId);
    if (idx == -1) return;
    final previousStatus = _activeRemoteTransfers[idx]['status'] as String?;
    final previousDetail = _activeRemoteTransfers[idx]['detail'] as String?;
    if (status != null) _activeRemoteTransfers[idx]['status'] = status;
    if (progress != null) _activeRemoteTransfers[idx]['progress'] = progress;
    if (detail != null) _activeRemoteTransfers[idx]['detail'] = detail;
    _activeRemoteTransfers.refresh();
    if ((status != null && status != previousStatus) ||
        (detail != null && detail != previousDetail) ||
        progress == 1.0) {
      Get.log('RemoteShareTransfer: updated'
          ' id=$transferId'
          ' status=${status ?? previousStatus}'
          ' detail=${detail ?? previousDetail}'
          ' progress=${progress ?? _activeRemoteTransfers[idx]['progress']}');
      _telemetry.event(transferId, 'ui_transfer_updated', data: {
        if (status != null) 'status': status,
        if (detail != null) 'detail': detail,
        if (progress != null) 'progress': progress,
      });
    }
  }

  @override
  void _scheduleTransferCleanup(String transferId) {
    _transferCleanupTimers[transferId]?.cancel();
    _transferCleanupTimers[transferId] = Timer(
      const Duration(seconds: _completedTransferCleanupSeconds),
      () {
        _activeRemoteTransfers.removeWhere((t) => t['id'] == transferId);
        _transferCleanupTimers.remove(transferId);
        Get.log('Auto-removed transfer: $transferId');
        _telemetry.event(transferId, 'ui_transfer_removed');
      },
    );
  }

  @override
  String? _firstActiveDownloadId() {
    for (final transfer in _activeRemoteTransfers) {
      if (transfer['isDownload'] != true) continue;
      final status = (transfer['status'] as String?) ?? '';
      if (!TransferStringUtils.isTerminalStatus(status)) {
        return transfer['id'] as String?;
      }
    }
    return null;
  }

  @override
  void _applyRateLimitToTransfer(
    String transferId,
    String targetUid, {
    Duration? retryAfter,
    required bool serverTriggered,
  }) {
    if (serverTriggered) _requestService.markRateLimited(targetUid);
    final wait = retryAfter ?? _requestService.rateLimitRemaining(targetUid);
    final waitLabel = wait != null ? _formatRateLimitWait(wait) : 'a moment';
    final status =
        wait != null ? 'Rate limited (retry in $waitLabel)' : 'Rate limited';
    final detail = wait != null
        ? 'Retry in $waitLabel'
        : (serverTriggered ? 'Server rate limit' : 'Client rate limit');
    _updateTransfer(transferId, status: status, detail: detail);
    _scheduleTransferCleanup(transferId);
    _telemetry.end(transferId, 'rate-limited', data: {
      'retryAfterSeconds': wait?.inSeconds,
      'source': serverTriggered ? 'server' : 'client',
    });
    final windowMinutes = _requestService.clientRateLimitWindow.inMinutes;
    final windowLabel =
        windowMinutes <= 1 ? 'minute' : '$windowMinutes minutes';
    AppToast.info(
      'Rate limit reached',
      detail:
          'You can send up to ${_requestService.clientRateLimitMax} request(s) '
          'per $windowLabel to the same recipient. Try again in $waitLabel.',
    );
  }

  @override
  String _formatRateLimitWait(Duration wait) {
    final seconds = wait.inSeconds;
    if (seconds <= 0) return 'a moment';
    if (seconds < 60) return '${seconds}s';
    return '${(seconds / 60).ceil()}m';
  }
}
