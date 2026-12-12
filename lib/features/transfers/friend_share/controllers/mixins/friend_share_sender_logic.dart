part of '../friend_share_workflow.dart';

extension FriendShareSenderLogic on FriendShareWorkflow {
  /// After this long without an answer the sender is told the recipient may
  /// not have seen the request, and the notification is sent again.
  static const _slowAcceptanceHint = Duration(seconds: 12);

  Future<_AcceptanceResult> _waitForAcceptance(
    String friendUid,
    String requestId,
    String effectiveId, {
    Future<void> Function()? resendNotification,
  }) async {
    final completer = Completer<_AcceptanceResult>();
    StreamSubscription<TransferRequest?>? sub;
    Timer? timeout;
    Timer? slowHint;

    sub = _requestService.watchRequest(friendUid, requestId).listen((event) {
      if (event == null) return;
      final status = event.status;
      if (status == TransferRequestStatus.accepted) {
        final deviceId = event.acceptedDeviceId;
        sub?.cancel();
        timeout?.cancel();
        slowHint?.cancel();
        if (!completer.isCompleted) {
          completer.complete(_AcceptanceResult.accepted(deviceId, event));
        }
      } else if (status == TransferRequestStatus.rejected) {
        sub?.cancel();
        timeout?.cancel();
        slowHint?.cancel();
        if (!completer.isCompleted) {
          completer.complete(const _AcceptanceResult.rejected());
        }
      } else if (status == TransferRequestStatus.cancelled) {
        sub?.cancel();
        timeout?.cancel();
        slowHint?.cancel();
        if (!completer.isCompleted) {
          completer.complete(const _AcceptanceResult.cancelled());
        }
      }
    }, onError: (Object error) {
      sub?.cancel();
      timeout?.cancel();
      slowHint?.cancel();
      if (completer.isCompleted) {
        return;
      }
      if (_requestService.isPermissionDeniedReadError(error)) {
        completer.complete(const _AcceptanceResult.requestUnavailable());
        return;
      }
      completer.completeError(error);
    });

    slowHint = Timer(_slowAcceptanceHint, () {
      if (completer.isCompleted) return;
      _update(
        effectiveId,
        detail: 'Still waiting. Ask them to open Zap, then it will continue.',
      );
      if (resendNotification != null) unawaited(resendNotification());
    });

    timeout = Timer(const Duration(seconds: 60), () {
      slowHint?.cancel();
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
      if (Zap.isRegistered<NotificationService>()) {
        final fileName = _transfers[id]?.fileName ?? 'Transfer';
        await Zap.find<NotificationService>().failTransferNotification(
          transferId: id,
          fileName: fileName,
          isDownload: false,
          status: 'Request unavailable',
          detail: AppCopy.text('ui9b839d1'),
        );
      }
      _update(
        id,
        status: 'Request unavailable',
        detail: AppCopy.text('ui9b839d1'),
      );
      _scheduleCleanup(id);
      _telemetry.end(id, 'request_unavailable');
    }
    _updateFriendRecovery(
      transferIds,
      status: 'Request unavailable',
      detail: AppCopy.text('ui9b839d1'),
    );
    AppToast.info(AppCopy.text('ui1bae747e'));
  }

  Future<void> _handleRejectionOrTimeout(String friendUid, String requestId,
      Iterable<String> transferIds, String telemetryEndReason) async {
    _orchestration.markRequestResolved(requestId);
    for (final id in transferIds) {
      await _progressService.markCancelled(id);
      if (Zap.isRegistered<NotificationService>()) {
        final fileName = _transfers[id]?.fileName ?? 'Transfer';
        await Zap.find<NotificationService>().cancelledTransferNotification(
          transferId: id,
          fileName: fileName,
          isDownload: false,
          status: 'Request expired or rejected',
          detail: AppCopy.text('ui61753079'),
        );
      }
      _update(id, status: 'Rejected or timed out');
      _scheduleCleanup(id);
      _telemetry.end(id, telemetryEndReason);
    }
    _updateFriendRecovery(
      transferIds,
      status: 'Rejected or timed out',
      detail: AppCopy.text('ui3434c2ff'),
    );
    AppToast.info(AppCopy.text('ui3e21cc4b'));
  }

  Future<void> _cancelPendingRequest(
      String friendUid, String requestId, Iterable<String> transferIds) async {
    for (final id in transferIds) {
      _update(id, status: 'Cancelling…');
      _setAction(id);
    }
    try {
      await _requestService.cancelRequest(requestId, recipientUid: friendUid);
      _orchestration.markRequestResolved(requestId);
    } catch (e) {
      for (final id in transferIds) {
        // The request is still pending, so keep the row live and cancellable.
        _update(id,
            status: 'Cancel failed',
            detail: ErrorFeedbackMapper.toastDetail(e),
            phase: TransferUiPhase.waiting);
        _setAction(id);
      }
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: AppCopy.text('ui57610f00'),
        fallbackDetail: AppCopy.text('uidab04c8e'),
      );
      return;
    }

    for (final id in transferIds) {
      await _progressService.markCancelled(id);
      if (Zap.isRegistered<NotificationService>()) {
        final fileName = _transfers[id]?.fileName ?? 'Transfer';
        await Zap.find<NotificationService>().cancelledTransferNotification(
          transferId: id,
          fileName: fileName,
          isDownload: false,
          status: 'Transfer cancelled',
          detail: AppCopy.text('uia9b0c64'),
        );
      }
      _update(id, status: 'Cancelled', detail: AppCopy.text('uidc1b10a2'));
      _scheduleCleanup(id);
      _telemetry.end(id, 'cancelled', data: {'reason': 'user_cancelled'});
    }
    _clearFriendRecovery(transferIds);
    AppToast.info(AppCopy.text('ui35eb80b5'));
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
