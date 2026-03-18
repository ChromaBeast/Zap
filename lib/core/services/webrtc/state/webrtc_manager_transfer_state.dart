part of '../webrtc_manager.dart';

mixin _WebRTCManagerTransferState {
  // Transfer state.
  dynamic _fileSink; // IOSink on mobile, List<int> on web
  int _receivedBytes = 0;
  int _expectedSize = 0;
  String? _incomingFileName;
  bool _isCompressed = false;
  final List<int> _webReceivedChunks = [];

  /// True when the sender's 'end' signal has arrived but we have not yet
  /// received all expected bytes. Finalization is deferred until the
  /// last chunk arrives (fixes stuck-at-41% on Android).
  bool _endSignalPending = false;

  final int _maxFileSizeBytes = 2 * 1024 * 1024 * 1024; // 2 GB

  final List<RTCIceCandidate> _queuedCandidates = [];
  final Map<String, List<RTCIceCandidate>> _preSessionCandidates = {};
  final Set<String> _pendingOfferTransferIds = <String>{};

  final List<void Function(String transferId, double progress)>
      _progressListeners = [];
  final List<
          void Function(String transferId, int receivedBytes, int totalBytes)>
      _resumeListeners = [];
  final List<void Function(String transferId, int offset, int totalBytes)>
      _senderResumeListeners = [];
  final List<void Function(String path)> _fileReceivedListeners = [];
  final List<
      bool Function(
          String fileName,
          String deviceId,
          int size,
          String transferId,
          String? remoteUserId)> _incomingRequestHandlers = [];

  Map<String, dynamic>? _bufferedIncomingRequest;
  String? _incomingTransferId;
  Completer<int>? _transferAcceptanceCompleter;

  PlatformFile? _hostedFile;
}
