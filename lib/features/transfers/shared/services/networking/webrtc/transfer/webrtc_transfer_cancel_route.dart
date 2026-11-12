part of '../webrtc_manager.dart';

extension WebRTCTransferCancelRoute on WebRTCManager {
  /// [TransferCancelRouter] entry: cancels [transferId] through
  /// [cancelActiveTransfer] when one of this manager's sessions carries it.
  Future<bool> _cancelRoutedTransfer(String transferId) async {
    final session = _sessionForTransferOrSession(transferId: transferId);
    if (session == null) return false;
    final actor =
        session.incomingTransferId == transferId ? 'receiver' : 'sender';
    final finalization = await cancelActiveTransfer(
      transferId: transferId,
      actor: actor,
      reason: 'notification_cancelled',
    );
    return finalization != null;
  }
}
