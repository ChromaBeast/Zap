part of 'webrtc_manager.dart';

extension WebRTCConnectionHandlerInit on WebRTCManager {
  /// Initializes the WebRTC connection handler with the local device ID.
  /// Sets up signaling listeners for offers, answers, and ICE candidates.
  Future<void> init(String myDeviceId) async {
    _myDeviceId = myDeviceId;
    _isInitiator = false;

    _signaling?.onOffer = (data) async {
      Get.log(
          'WebRTC: Received offer from ${data['senderDeviceId']} (User: ${data['senderId']})');
      _remoteDeviceId = data['senderDeviceId'];
      _remoteUserId = data['senderId'];
      final transferId = data['transferId'] as String?;
      if (transferId == null) {
        Get.log('WebRTC: Offer missing transferId — ignoring');
        return;
      }
      final isValid = await _validateSession(
        senderUid: _remoteUserId!,
        transferId: transferId,
        recipientDeviceId: _myDeviceId,
        senderDeviceIdFromSignal: _remoteDeviceId,
      );
      if (!isValid) {
        Get.log('WebRTC: Invalid session for offer — ignoring');
        return;
      }
      _activeTransferSessionId = transferId;
      final offer = RTCSessionDescription(data['sdp'], data['sdpType']);
      await _handleOffer(offer);
    };

    _signaling?.onAnswer = (data) async {
      Get.log('WebRTC: Received answer');
      final transferId = data['transferId'] as String?;
      if (transferId == null || transferId != _activeTransferSessionId) {
        Get.log('WebRTC: Answer transferId mismatch — ignoring');
        return;
      }
      final answer = RTCSessionDescription(data['sdp'], data['sdpType']);
      await _handleAnswer(answer);
    };

    _signaling?.onIceCandidate = (data) async {
      final transferId = data['transferId'] as String?;
      if (transferId == null || transferId != _activeTransferSessionId) {
        Get.log('WebRTC: Candidate transferId mismatch — ignoring');
        return;
      }
      final candidate = RTCIceCandidate(
        data['candidate'],
        data['sdpMid'],
        data['sdpMLineIndex'],
      );
      await _handleRemoteCandidate(candidate);
    };

    if (_signaling != null) await _signaling!.listen(myDeviceId);
    Get.log('WebRTC: Listening for signals on device $myDeviceId');
  }
}
