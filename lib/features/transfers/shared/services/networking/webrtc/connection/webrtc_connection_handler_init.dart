part of '../webrtc_manager.dart';

extension WebRTCConnectionHandlerInit on WebRTCManager {
  /// Initializes the WebRTC connection handler with the local device ID.
  /// Sets up signaling listeners for offers, answers, and ICE candidates.
  Future<void> init(String myDeviceId) async {
    _myDeviceId = myDeviceId;
    _isInitiator = false;
    _logTransferState('signaling_init', data: {
      'listenDeviceId': myDeviceId,
    });

    _signaling?.onOffer = (data) async {
      await _handleIncomingOfferSignal(data);
    };

    _signaling?.onAnswer = (data) async {
      await _handleIncomingAnswerSignal(data);
    };

    _signaling?.onIceCandidate = (data) async {
      await _handleIncomingIceCandidateSignal(data);
    };

    if (_signaling != null) await _signaling!.listen(myDeviceId);
    Get.log(
      'WebRTC: Listening for signals on device '
      '${TransferDiagnosticsPolicy.publicId(myDeviceId)}',
    );
    _logTransferState('signaling_listening', data: {
      'listenDeviceId': myDeviceId,
    });
  }
}
