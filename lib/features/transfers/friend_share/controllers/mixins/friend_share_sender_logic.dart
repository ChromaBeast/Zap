part of '../friend_share_workflow.dart';

extension FriendShareSenderLogic on FriendShareWorkflow {
  Future<_AcceptanceResult> _waitForAcceptance(
      String friendUid, String requestId, String effectiveId) async {
    final completer = Completer<_AcceptanceResult>();
    StreamSubscription<TransferRequest?>? sub;
    Timer? timeout;

    sub = _requestService.watchRequest(friendUid, requestId).listen((event) {
      if (event == null) return;
      final status = event.status;
      if (status == TransferRequestStatus.accepted) {
        final deviceId = event.acceptedDeviceId;
        sub?.cancel();
        timeout?.cancel();
        if (!completer.isCompleted) {
          completer.complete(_AcceptanceResult.accepted(deviceId, event));
        }
      } else if (status == TransferRequestStatus.rejected) {
        sub?.cancel();
        timeout?.cancel();
        if (!completer.isCompleted) {
          completer.complete(const _AcceptanceResult.rejected());
        }
      } else if (status == TransferRequestStatus.cancelled) {
        sub?.cancel();
        timeout?.cancel();
        if (!completer.isCompleted) {
          completer.complete(const _AcceptanceResult.cancelled());
        }
      }
    }, onError: (Object error) {
      sub?.cancel();
      timeout?.cancel();
      if (completer.isCompleted) {
        return;
      }
      if (_requestService.isPermissionDeniedReadError(error)) {
        completer.complete(const _AcceptanceResult.requestUnavailable());
        return;
      }
      completer.completeError(error);
    });

    timeout = Timer(const Duration(seconds: 60), () {
      sub?.cancel();
      if (!completer.isCompleted) {
        completer.complete(const _AcceptanceResult.timedOut());
      }
    });

    return completer.future;
  }

  Future<void> _handleRequestUnavailable(
    String friendUid,
    String requestId,
    Iterable<String> transferIds,
  ) async {
    _orchestration.markRequestResolved(requestId);

    for (final id in transferIds) {
      await _progressService.markFailed(
        id,
        'Request unavailable',
      );
      if (AppResources.isRegistered<NotificationService>()) {
        final fileName = _transfers[id]?.fileName ?? 'Transfer';
        await AppResources.find<NotificationService>().failTransferNotification(
          transferId: id,
          fileName: fileName,
          isDownload: false,
          status: 'Request unavailable',
          detail: 'Permission denied while checking request status.',
        );
      }
      _update(
        id,
        status: 'Request unavailable',
        detail: 'Permission denied while checking request status.',
      );
      _scheduleCleanup(id);
      _telemetry.end(id, 'request_unavailable');
    }
    _updateFriendRecovery(
      transferIds,
      status: 'Request unavailable',
      detail: 'Permission denied while checking request status.',
    );
    AppToast.info('Transfer request is no longer available');
  }

  Future<void> _handleRejectionOrTimeout(String friendUid, String requestId,
      Iterable<String> transferIds, String telemetryEndReason) async {
    _orchestration.markRequestResolved(requestId);
    for (final id in transferIds) {
      await _progressService.markCancelled(id);
      if (AppResources.isRegistered<NotificationService>()) {
        final fileName = _transfers[id]?.fileName ?? 'Transfer';
        await AppResources.find<NotificationService>().cancelledTransferNotification(
          transferId: id,
          fileName: fileName,
          isDownload: false,
          status: 'Request expired or rejected',
          detail: 'The recipient did not accept the transfer.',
        );
      }
      _update(id, status: 'Rejected or timed out');
      _scheduleCleanup(id);
      _telemetry.end(id, telemetryEndReason);
    }
    _updateFriendRecovery(
      transferIds,
      status: 'Rejected or timed out',
      detail: 'Friend did not accept the transfer.',
    );
    AppToast.info('Friend did not accept the transfer');
  }

  Future<void> _cancelPendingRequest(
      String friendUid, String requestId, Iterable<String> transferIds) async {
    for (final id in transferIds) {
      _update(id, status: 'Cancelling...');
      _setAction(id);
    }
    try {
      await _requestService.cancelRequest(requestId, recipientUid: friendUid);
      _orchestration.markRequestResolved(requestId);
    } catch (e) {
      for (final id in transferIds) {
        _update(id, status: 'Cancel failed', detail: e.toString());
        _setAction(id);
      }
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: 'Failed to cancel transfer',
        fallbackDetail: 'Please try cancelling again.',
      );
      return;
    }

    for (final id in transferIds) {
      await _progressService.markCancelled(id);
      if (AppResources.isRegistered<NotificationService>()) {
        final fileName = _transfers[id]?.fileName ?? 'Transfer';
        await AppResources.find<NotificationService>().cancelledTransferNotification(
          transferId: id,
          fileName: fileName,
          isDownload: false,
          status: 'Transfer cancelled',
          detail: 'Cancelled by you.',
        );
      }
      _update(id, status: 'Cancelled', detail: 'Cancelled by you');
      _scheduleCleanup(id);
      _telemetry.end(id, 'cancelled', data: {'reason': 'user_cancelled'});
    }
    _clearFriendRecovery(transferIds);
    AppToast.info('Transfer cancelled');
  }
}

enum _AcceptanceDecision {
  accepted,
  rejected,
  cancelled,
  timedOut,
  requestUnavailable,
}

class _AcceptanceResult {
  final _AcceptanceDecision decision;
  final String? deviceId;
  final TransferRequest? request;

  const _AcceptanceResult.accepted(this.deviceId, this.request)
      : decision = _AcceptanceDecision.accepted;
  const _AcceptanceResult.rejected()
      : decision = _AcceptanceDecision.rejected,
        deviceId = null,
        request = null;
  const _AcceptanceResult.cancelled()
      : decision = _AcceptanceDecision.cancelled,
        deviceId = null,
        request = null;
  const _AcceptanceResult.timedOut()
      : decision = _AcceptanceDecision.timedOut,
        deviceId = null,
        request = null;
  const _AcceptanceResult.requestUnavailable()
      : decision = _AcceptanceDecision.requestUnavailable,
        deviceId = null,
        request = null;
}
