part of '../webrtc_manager.dart';

mixin _WebRTCManagerTransferState {
  final WebRTCTransferSessionStore _sessionStore = WebRTCTransferSessionStore();

  WebRTCTransferSession get _session => _sessionStore.currentSession;

  WebRTCTransferSession? _existingSessionForTransfer(
      String? transferSessionId) {
    if (transferSessionId == null) {
      return _session;
    }
    return _sessionStore.sessionFor(transferSessionId);
  }

  String? get _incomingTransferId => _session.incomingTransferId;

  set _hostedFile(PlatformFile? value) => _session.hostedFile = value;

  int get _maxFileSizeBytes =>
      kIsWeb ? WebRTCBrowserReceiveBuffer.maxBytes : 100 * 1024 * 1024 * 1024;

  List<RTCIceCandidate> get _queuedCandidates => _session.queuedCandidates;

  final List<void Function(String transferId, double progress)>
      _progressListeners = [];
  final List<
          void Function(String transferId, int receivedBytes, int totalBytes)>
      _resumeListeners = [];
  final List<void Function(String transferId, int offset, int totalBytes)>
      _senderResumeListeners = [];
  final List<void Function(String transferId, String path)>
      _fileReceivedListeners = [];
  final List<void Function(WebRTCTransferFinalization finalization)>
      _transferFinalizedListeners = [];
  final List<bool Function(IncomingTransferRequest request)>
      _incomingRequestHandlers = [];
  final Map<String, Completer<WebRTCTransferFinalization>>
      _pendingTransferFinalizationAcks = {};
}
