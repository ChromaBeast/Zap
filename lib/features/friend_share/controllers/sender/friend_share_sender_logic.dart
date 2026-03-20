part of '../friend_share_controller.dart';

extension FriendShareSenderLogic on FriendShareController {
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
          completer.complete(_AcceptanceResult.accepted(deviceId));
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
    });

    timeout = Timer(const Duration(seconds: 60), () {
      sub?.cancel();
      if (!completer.isCompleted) {
        completer.complete(const _AcceptanceResult.timedOut());
      }
    });

    return completer.future;
  }

  Future<void> _handleRejectionOrTimeout(String friendUid, String requestId,
      Iterable<String> transferIds, String telemetryEndReason) async {
    _requestService.deleteRequest(requestId, recipientUid: friendUid);
    for (final id in transferIds) {
      await _progressService.markCancelled(id);
      if (Get.isRegistered<NotificationService>()) {
        await Get.find<NotificationService>().cancelTransferNotification(id);
      }
      _update(id, status: 'Rejected or timed out');
      _scheduleCleanup(id);
      _telemetry.end(id, telemetryEndReason);
    }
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
      await _requestService.deleteRequest(requestId, recipientUid: friendUid);
    } catch (e) {
      for (final id in transferIds) {
        _update(id, status: 'Cancel failed', detail: e.toString());
        _setAction(id);
      }
      AppToast.error('Failed to cancel transfer', detail: e.toString());
      return;
    }

    for (final id in transferIds) {
      await _progressService.markCancelled(id);
      if (Get.isRegistered<NotificationService>()) {
        await Get.find<NotificationService>().cancelTransferNotification(id);
      }
      _update(id, status: 'Cancelled', detail: 'Cancelled by you');
      _scheduleCleanup(id);
      _telemetry.end(id, 'cancelled', data: {'reason': 'user_cancelled'});
    }
    AppToast.info('Transfer cancelled');
  }

}

enum _AcceptanceDecision { accepted, rejected, cancelled, timedOut }

class _AcceptanceResult {
  final _AcceptanceDecision decision;
  final String? deviceId;

  const _AcceptanceResult.accepted(this.deviceId)
      : decision = _AcceptanceDecision.accepted;
  const _AcceptanceResult.rejected()
      : decision = _AcceptanceDecision.rejected,
        deviceId = null;
  const _AcceptanceResult.cancelled()
      : decision = _AcceptanceDecision.cancelled,
        deviceId = null;
  const _AcceptanceResult.timedOut()
      : decision = _AcceptanceDecision.timedOut,
        deviceId = null;
}
