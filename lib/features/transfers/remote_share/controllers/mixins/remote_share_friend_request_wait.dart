part of '../remote_share_workflow.dart';

/// Waits for the friend to accept, reject or ignore one transfer request,
/// then starts the transfer or fails it.
class _FriendRequestWait {
  _FriendRequestWait(
    this._owner, {
    required this.file,
    required this.targetUid,
    required this.transferId,
    required this.requestId,
    required this.progressNodeFuture,
  });

  final _RemoteShareFriendSendMixin _owner;
  final ShareableFile file;
  final String targetUid;
  final String transferId;
  final String requestId;
  final Future<void> progressNodeFuture;
  StreamSubscription<TransferRequest?>? _streamSub;
  Timer? _fallbackTimer;

  void start() {
    _streamSub = _owner._requestService
        .watchRequest(targetUid, requestId)
        .listen(_onRequest, onError: _onError);
    _fallbackTimer = Timer(const Duration(seconds: 60), _onTimeout);
  }

  void _closeWaiters() {
    _streamSub?.cancel();
    _fallbackTimer?.cancel();
    if (Zap.isDialogOpen ?? false) Zap.back();
  }

  Future<void> _onRequest(TransferRequest? event) async {
    if (event == null) return;
    if (event.status == TransferRequestStatus.accepted &&
        event.acceptedDeviceId != null) {
      _closeWaiters();
      _owner._orchestration.markRequestResolved(requestId);
      await progressNodeFuture;
      unawaited(_owner._progressService.markAccepted(transferId));
      unawaited(_owner._progressService.markConnecting(transferId));
      _owner._clearRemoteRecovery([transferId]);
      _owner._startTransferToUserDevice(
        file,
        targetUid,
        event.acceptedDeviceId!,
        transferId: transferId,
        friendRequestId: requestId,
      );
      return;
    }
    if (event.status == TransferRequestStatus.rejected) {
      _closeWaiters();
      _owner._orchestration.markRequestResolved(requestId);
      unawaited(
        _owner._progressService.markCancelled(transferId),
      );
      _owner._failRemoteFriendTransfer(
        file: file,
        targetUid: targetUid,
        transferId: transferId,
        status: 'Rejected',
        detail: AppCopy.text('ui567eaecc'),
        telemetryEnd: 'rejected',
        retryLabel: 'Send again',
        toastTitle: 'Transfer rejected by recipient',
        infoToast: true,
      );
      return;
    }
    if (event.status == TransferRequestStatus.accepted) {
      _closeWaiters();
      _owner._orchestration.markRequestResolved(requestId);
      _owner._failRemoteFriendTransfer(
        file: file,
        targetUid: targetUid,
        transferId: transferId,
        status: 'Failed (request)',
        detail: AppCopy.text('ui5717ee8e'),
        telemetryEnd: 'failed',
        telemetryData: {'reason': 'accepted_device_missing'},
        toastTitle: 'Accepted request missing target device',
      );
    }
  }

  void _onError(Object error) {
    _closeWaiters();
    final unavailable =
        _owner._requestService.isPermissionDeniedReadError(error);
    _owner._failRemoteFriendTransfer(
      file: file,
      targetUid: targetUid,
      transferId: transferId,
      status: unavailable ? 'Request unavailable' : 'Failed (request)',
      detail: unavailable ? AppCopy.text('ui9b839d1') : error.toString(),
      telemetryEnd: unavailable ? 'request_unavailable' : 'failed',
      telemetryData: {'error': error.toString()},
      toastTitle: unavailable
          ? 'Transfer request is no longer available'
          : 'Failed to read request status',
      toastDetail: unavailable ? null : error.toString(),
      infoToast: unavailable,
    );
  }

  void _onTimeout() {
    _closeWaiters();
    _owner._orchestration.markRequestResolved(requestId);
    _owner._failRemoteFriendTransfer(
      file: file,
      targetUid: targetUid,
      transferId: transferId,
      status: 'No response',
      detail: AppCopy.text('ui28765aea'),
      telemetryEnd: 'timeout',
      toastTitle: 'No response from recipient',
      infoToast: true,
    );
  }
}
