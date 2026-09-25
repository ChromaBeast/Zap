part of '../remote_share_workflow.dart';

mixin _RemoteShareWebRTCCancel on _RemoteShareStateMixin {
  @override
  void _setLiveCancelAction(String transferId) {
    final index =
        _activeRemoteTransfers.indexWhere((item) => item.id == transferId);
    if (index == -1) return;
    final transfer = _activeRemoteTransfers[index];
    if (transfer.phase.isTerminal ||
        TransferStringUtils.isTerminalStatus(transfer.status) ||
        transfer.id.startsWith('remote_request:')) {
      _setTransferActions(transferId);
      return;
    }
    _setTransferActions(
      transferId,
      secondaryLabel: 'Cancel',
      secondaryAction: () {
        unawaited(_showCancelTransferDialog(transferId));
      },
    );
  }

  Future<void> _showCancelTransferDialog(String transferId) async {
    final transfer = _activeRemoteTransfers
        .firstWhereOrNull((item) => item.id == transferId);
    if (transfer == null ||
        transfer.phase.isTerminal ||
        TransferStringUtils.isTerminalStatus(transfer.status)) {
      return;
    }
    Zap.dialog(
      AppConfirmDialog(
        titleText: 'Cancel transfer?',
        contentText:
            'This will stop ${transfer.fileName} and remove the current connection.',
        secondaryLabel: 'Keep transfer',
        onSecondary: Zap.back,
        primaryLabel: 'Cancel transfer',
        primaryDestructive: true,
        onPrimary: () {
          Zap.back();
          unawaited(_cancelTransferFromUi(transferId));
        },
      ),
    );
  }

  Future<void> _cancelTransferFromUi(String transferId) async {
    final transfer = _activeRemoteTransfers
        .firstWhereOrNull((item) => item.id == transferId);
    if (transfer == null) return;
    _setTransferActions(transferId);
    _updateTransfer(
      transferId,
      status: 'Cancelling…',
      detail: 'Stopping transfer…',
      phase: TransferUiPhase.cancelled,
    );
    try {
      await _webRTCManager.cancelActiveTransfer(
        transferId: transferId,
        transferSessionId: _transferSessionIds[transferId],
        actor: transfer.isDownload ? 'receiver' : 'sender',
      );
    } catch (e) {
      _updateTransfer(
        transferId,
        status: 'Cancel failed',
        detail: e.toString(),
        phase: transfer.phase,
      );
      _setLiveCancelAction(transferId);
      AppToast.error('Failed to cancel transfer', detail: e.toString());
    }
  }
}
