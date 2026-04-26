part of 'transfer_runtime_models.dart';

String transferRuntimeStatusLabel(TransferRuntimeSnapshot snapshot) {
  final routeLabel = transferConnectionSubtypeLabel(snapshot.connectionSubtype);
  switch (snapshot.stage) {
    case TransferRuntimeStage.pending:
      return 'Waiting for acceptance...';
    case TransferRuntimeStage.accepted:
      return 'Accepted';
    case TransferRuntimeStage.connecting:
      return routeLabel == null
          ? 'Connecting...'
          : 'Connecting via $routeLabel...';
    case TransferRuntimeStage.transferring:
      return routeLabel == null
          ? 'Transferring...'
          : 'Transferring via $routeLabel...';
    case TransferRuntimeStage.finalizing:
      return 'Finalizing...';
    case TransferRuntimeStage.completed:
      if (snapshot.completionReason == 'skipped') {
        return 'Skipped existing file';
      }
      return 'Completed';
    case TransferRuntimeStage.cancelled:
      return 'Cancelled';
    case TransferRuntimeStage.failed:
      return snapshot.failureReason?.isNotEmpty == true
          ? snapshot.failureReason!
          : 'Failed';
  }
  return 'Preparing...';
}

String? transferConnectionSubtypeLabel(String subtype) {
  switch (subtype) {
    case TransferConnectionSubtype.lanSocket:
      return 'LAN';
    case TransferConnectionSubtype.nearbyNative:
      return 'Nearby';
    case TransferConnectionSubtype.nearbyCompat:
      return 'Nearby';
    case TransferConnectionSubtype.webrtcDirect:
      return 'Direct';
    case TransferConnectionSubtype.webrtcRelay:
      return 'Relay';
    default:
      return null;
  }
}

TransferUiPhase transferRuntimeUiPhase(TransferRuntimeSnapshot snapshot) {
  switch (snapshot.stage) {
    case TransferRuntimeStage.pending:
    case TransferRuntimeStage.accepted:
      return TransferUiPhase.waiting;
    case TransferRuntimeStage.connecting:
      return TransferUiPhase.preparing;
    case TransferRuntimeStage.transferring:
      return TransferUiPhase.transferring;
    case TransferRuntimeStage.finalizing:
      return TransferUiPhase.verifying;
    case TransferRuntimeStage.completed:
      return TransferUiPhase.completed;
    case TransferRuntimeStage.cancelled:
      return TransferUiPhase.cancelled;
    case TransferRuntimeStage.failed:
      return TransferUiPhase.failed;
  }
  return TransferUiPhase.preparing;
}

