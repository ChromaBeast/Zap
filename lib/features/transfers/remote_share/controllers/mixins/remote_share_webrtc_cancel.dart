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
      secondaryLabel: AppCopy.text('ui35afca3b'),
      secondaryKind: TransferActionKind.cancel,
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
    if (BulkTransferCancel.confirmed) {
      // "Cancel all" already asked once for every row.
      unawaited(_cancelTransferFromUi(transferId));
      return;
    }
    Zap.dialog(
      AppConfirmDialog(
        titleText: AppCopy.text('uidf515d7'),
        contentText:
            AppCopy.text('uif03a7352', [(transfer.fileName).toString()]),
        secondaryLabel: AppCopy.text('ui8228f82b'),
        onSecondary: Zap.back,
        primaryLabel: AppCopy.text('ui5f355512'),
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
      detail: AppCopy.text('ui6d23bbbc'),
      phase: TransferUiPhase.cancelled,
    );
    try {
      final cancelled = await _webRTCManager.cancelActiveTransfer(
        transferId: transferId,
        transferSessionId: _transferSessionIds[transferId],
        actor: transfer.isDownload ? 'receiver' : 'sender',
      );
      if (cancelled == null && transfer.isDownload) {
        // The sender has not connected yet, so no session reports the end.
        _handleTransferFinalized(WebRTCTransferFinalization(
          transferId: transferId,
          status: 'cancelled',
          actor: 'receiver',
          reason: 'user_cancelled',
        ));
      }
    } catch (e) {
      _updateTransfer(
        transferId,
        status: 'Cancel failed',
        detail: ErrorFeedbackMapper.toastDetail(e),
        phase: transfer.phase,
      );
      _setLiveCancelAction(transferId);
      AppToast.error(AppCopy.text('ui57610f00'),
          detail: ErrorFeedbackMapper.toastDetail(e));
    }
  }
}
