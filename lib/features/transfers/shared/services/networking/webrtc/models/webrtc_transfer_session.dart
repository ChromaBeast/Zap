import 'dart:async';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:cryptography/cryptography.dart';

import '../models/webrtc_transfer_models.dart';

class WebRTCTransferSession {
  String? activeTransferSessionId;
  String? remoteDeviceId;
  String? remoteUserId;
  String? remoteDisplayName;
  RTCPeerConnection? peerConnection;
  RTCDataChannel? dataChannel;
  bool isInitiator = false;
  bool allowPrivateHostCandidates = true;
  bool remoteSupportsCandidateBatching = false;
  bool remoteSupportsNegotiatedDataChannel = false;
  WebRTCConnectionProfile connectionProfile = WebRTCConnectionProfile.balanced;
  String? lastReceivedOfferSdp;
  String? lastSelectedIcePairLogKey;
  String connectionState = '';
  String iceConnectionState = '';
  String iceGatheringState = '';
  String dataChannelState = '';
  String turnDiagnostics = '';
  WebRTCConnectionRoute activeConnectionRoute = WebRTCConnectionRoute.unknown;

  dynamic fileSink;
  int receivedBytes = 0;
  int expectedSize = 0;
  String? incomingFileName;
  String? incomingRelativePath;
  String? incomingSha256;
  String? incomingTempPath;
  bool isCompressed = false;
  final List<int> webReceivedChunks = [];
  bool endSignalPending = false;
  final List<Uint8List> bufferedIncomingChunks = [];
  String? outgoingTransferId;
  String? outgoingFileName;
  int outgoingFileSize = 0;
  String? outgoingRelativePath;
  String? outgoingSourcePath;
  String? outgoingSha256;
  DateTime? outgoingStartedAt;
  DateTime? outgoingFirstByteAt;
  DateTime? incomingFirstByteAt;
  DateTime? incomingFinalizeStartedAt;
  bool cancelRequested = false;
  String? cancelActor;
  String? cancelReason;
  String? cancelTransferId;

  final List<RTCIceCandidate> queuedCandidates = [];
  final Map<String, List<RTCIceCandidate>> preSessionCandidates = {};
  final Set<String> pendingOfferTransferIds = <String>{};

  IncomingTransferRequest? bufferedIncomingRequest;
  String? incomingTransferId;
  Completer<int>? transferAcceptanceCompleter;
  Completer<void>? cryptoHandshakeCompleter;
  SimpleKeyPair? pendingCryptoKeyPair;
  SimpleKeyPair? preGeneratedCryptoKeyPair;
  WebRTCAppLayerCryptoState? cryptoState;
  String? cryptoTransferId;
  int outgoingChunkIndex = 0;
  int incomingChunkIndex = 0;
  PlatformFile? hostedFile;
  final BytesBuilder decryptedWriteBuffer = BytesBuilder(copy: false);


  // Flow control & backpressure fields
  int pendingWriteBytes = 0;
  bool isSenderPaused = false;
  bool isPausedByRemote = false;
  Completer<void>? flowControlCompleter;

  // FIFO queue for sequential incoming message processing
  Future<void> incomingProcessingQueue = Future.value();
  Future<void> controlQueue = Future.value();
  Future<void> dataQueue = Future.value();

  /// Timestamp (millisecondsSinceEpoch) of the last progress listener
  /// notification fired for the incoming transfer. Used for 100ms throttle.
  int? lastProgressNotifyMs;
}

class WebRTCAppLayerCryptoState {
  const WebRTCAppLayerCryptoState({
    required this.transferId,
    required this.encryptionKey,
    required this.authKey,
  });

  final String transferId;
  final SecretKey encryptionKey;
  final List<int> authKey;
}
