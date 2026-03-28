part of '../webrtc_manager.dart';

extension WebRTCTransferReceiverControl on WebRTCManager {
  void acceptIncomingTransfer({String? transferSessionId}) async {
    if (transferSessionId != null) {
      _resolveSessionForTransfer(transferSessionId, activate: true);
    }
    if (_incomingFileName == null) return;

    Get.log('Accepting transfer: $_incomingFileName');
    _logTransferState('receive_accept_sent',
        transferId: _incomingTransferId,
        data: {
          'fileName': _incomingFileName,
          'resumeOffset': _receivedBytes,
        });

    if (kIsWeb) {
      _webReceivedChunks.clear();
      _fileSink = true;
    } else {
      final resolution = await _resolveIncomingReceiveResolution(this);
      final file = File(resolution.tempPath);
      await file.parent.create(recursive: true);
      _fileSink = file.openWrite(
          mode: _receivedBytes > 0 ? FileMode.append : FileMode.write);
    }

    if (_dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
      _dataChannel!.send(RTCDataChannelMessage(jsonEncode({
        'type': 'accept',
        'offset': _receivedBytes,
      })));
    }

    _flushBufferedIncomingChunks(transferSessionId: transferSessionId);
    unawaited(_finalizeIncomingTransferIfReady(
      transferSessionId: transferSessionId,
    ));
  }

  void rejectIncomingTransfer({String? transferSessionId}) {
    if (transferSessionId != null) {
      _resolveSessionForTransfer(transferSessionId, activate: true);
    }
    Get.log('Rejecting transfer');
    _logTransferState('receive_reject_sent',
        transferId: _incomingTransferId,
        data: {
          'fileName': _incomingFileName,
        });
    _incomingFileName = null;
    _expectedSize = 0;
    _fileSink = null;
    _bufferedIncomingChunks.clear();

    if (_dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
      _dataChannel!.send(RTCDataChannelMessage(jsonEncode({'type': 'reject'})));
    }
  }
}
