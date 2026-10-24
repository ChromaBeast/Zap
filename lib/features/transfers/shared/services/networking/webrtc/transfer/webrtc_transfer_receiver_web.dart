part of '../webrtc_manager.dart';

class _BrowserReceiveResult {
  const _BrowserReceiveResult({required this.verified, required this.saved});
  final bool verified;
  final bool saved;
}

extension WebRTCTransferReceiverWeb on WebRTCManager {
  String? _expectedBrowserChecksum(WebRTCTransferSession session) {
    final plan = Zap.find<ReceivePreferencesService>().pendingPlan;
    final plannedFile = plan?.fileForTransfer(session.incomingTransferId) ??
        (plan?.files.length == 1 ? plan?.files.first : null);
    return plannedFile?.sha256 ?? session.incomingSha256;
  }

  Future<_BrowserReceiveResult> _saveBrowserDownload(
      WebRTCTransferSession session) async {
    var verified = false;
    try {
      verified = !session.isCompressed &&
          await session.webReceivedChunks.verify(
            size: session.expectedSize,
            expectedSha256: session.incomingSha256,
          );
      if (!verified) {
        _logTransferState('receive_finalize_checksum_failed',
            transferId: session.incomingTransferId);
        return const _BrowserReceiveResult(verified: false, saved: false);
      }
      WebFileSaver.saveChunks(
          session.webReceivedChunks.chunks, session.incomingFileName ?? 'file');
      for (final listener in List.of(_fileReceivedListeners)) {
        listener(session.incomingTransferId ?? '', 'Browser Downloads');
      }
      _logTransferState('receive_finalize_web_saved',
          transferId: session.incomingTransferId,
          data: {'verified': session.incomingSha256 != null});
      return const _BrowserReceiveResult(verified: true, saved: true);
    } catch (error) {
      _logTransferState('receive_finalize_web_failed',
          transferId: session.incomingTransferId,
          data: {'error': error.toString()});
      return _BrowserReceiveResult(verified: verified, saved: false);
    } finally {
      session.webReceivedChunks.clear();
      session.fileSink = null;
      Zap.find<ReceivePreferencesService>()
          .completeTransfer(session.incomingTransferId);
    }
  }
}
