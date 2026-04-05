part of '../webrtc_manager.dart';

mixin _WebRTCManagerTransferState {
  final WebRTCTransferSessionStore _sessionStore = WebRTCTransferSessionStore();

  WebRTCTransferSession get _session => _sessionStore.currentSession;

  /// True when the sender's 'end' signal has arrived but we have not yet
  /// received all expected bytes. Finalization is deferred until the
  /// last chunk arrives (fixes stuck-at-41% on Android).
  dynamic get _fileSink => _session.fileSink;
  set _fileSink(dynamic value) => _session.fileSink = value;

  int get _receivedBytes => _session.receivedBytes;
  set _receivedBytes(int value) => _session.receivedBytes = value;

  int get _expectedSize => _session.expectedSize;
  set _expectedSize(int value) => _session.expectedSize = value;

  String? get _incomingFileName => _session.incomingFileName;
  set _incomingFileName(String? value) => _session.incomingFileName = value;

  String? get _incomingRelativePath => _session.incomingRelativePath;
  set _incomingRelativePath(String? value) =>
      _session.incomingRelativePath = value;

  String? get _incomingSha256 => _session.incomingSha256;
  set _incomingSha256(String? value) => _session.incomingSha256 = value;

  bool get _isCompressed => _session.isCompressed;
  set _isCompressed(bool value) => _session.isCompressed = value;

  List<int> get _webReceivedChunks => _session.webReceivedChunks;
  List<Uint8List> get _bufferedIncomingChunks =>
      _session.bufferedIncomingChunks;

  bool get _endSignalPending => _session.endSignalPending;
  set _endSignalPending(bool value) => _session.endSignalPending = value;

  final int _maxFileSizeBytes = 2 * 1024 * 1024 * 1024; // 2 GB

  List<RTCIceCandidate> get _queuedCandidates => _session.queuedCandidates;
  Map<String, List<RTCIceCandidate>> get _preSessionCandidates =>
      _session.preSessionCandidates;
  Set<String> get _pendingOfferTransferIds => _session.pendingOfferTransferIds;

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

  IncomingTransferRequest? get _bufferedIncomingRequest =>
      _session.bufferedIncomingRequest;
  set _bufferedIncomingRequest(IncomingTransferRequest? value) =>
      _session.bufferedIncomingRequest = value;

  String? get _incomingTransferId => _session.incomingTransferId;
  set _incomingTransferId(String? value) => _session.incomingTransferId = value;

  Completer<int>? get _transferAcceptanceCompleter =>
      _session.transferAcceptanceCompleter;
  set _transferAcceptanceCompleter(Completer<int>? value) =>
      _session.transferAcceptanceCompleter = value;

  PlatformFile? get _hostedFile => _session.hostedFile;
  set _hostedFile(PlatformFile? value) => _session.hostedFile = value;
}
