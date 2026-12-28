import 'dart:async';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:cryptography/cryptography.dart';
import 'package:zap/shared/models/share_content_kind.dart';

import '../lan/webrtc_lan_handshake.dart';
import '../lan/webrtc_lan_links.dart';
import '../models/webrtc_transfer_models.dart';
import 'webrtc_chunk_cipher.dart';
import 'webrtc_incremental_digest.dart';
import 'webrtc_stream_inflater.dart';
import 'webrtc_browser_receive_buffer.dart';

class WebRTCTransferSession {
  String? activeTransferSessionId;
  String? remoteDeviceId;
  String? remoteUserId;
  String? remoteDisplayName;
  RTCPeerConnection? peerConnection;
  RTCDataChannel? dataChannel;
  bool isInitiator = false;

  /// Offers let in whose connection is still being built. Such a session
  /// already takes a place in the pool.
  int offerSetupsInProgress = 0;
  bool allowPrivateHostCandidates = true;
  bool remoteSupportsCandidateBatching = false;
  bool remoteSupportsNegotiatedDataChannel = false;

  /// Transfer features the remote advertised in its offer or answer; see
  /// `webRtcLocalTransferFeatures`. Empty for peers that predate the field.
  Set<String> remoteTransferFeatures = const <String>{};
  WebRTCConnectionProfile connectionProfile = WebRTCConnectionProfile.balanced;
  String? lastReceivedOfferSdp;
  String? lastSelectedIcePairLogKey;
  String connectionState = '';
  String iceConnectionState = '';
  String iceGatheringState = '';
  String dataChannelState = '';
  String turnDiagnostics = '';
  WebRTCConnectionRoute activeConnectionRoute = WebRTCConnectionRoute.unknown;

  /// True once this session's peer connection includes TURN servers (relay
  /// attempt or mid-transfer escalation). Guards against repeat escalations.
  bool usingRelayCandidates = false;

  /// Set when a mid-transfer relay escalation has been tried for this
  /// session, so a second failure falls through to teardown instead of
  /// looping on setConfiguration + ICE restart.
  bool relayEscalationAttempted = false;

  /// An ICE restart offer for this session is being built.
  bool iceRestartInProgress = false;

  /// Goes up each time the connection is torn down, so work started on an
  /// earlier connection can tell that it is out of date.
  int connectionGeneration = 0;

  dynamic fileSink;

  /// True from the user's (or approval's) accept until [fileSink] is open.
  bool incomingAcceptInProgress = false;

  /// Offers that raised a prompt since the last accept or reject.
  int undecidedOffers = 0;
  ShareContentKind incomingContentKind = ShareContentKind.file;
  int receivedBytes = 0;
  int expectedSize = 0;
  String? incomingFileName;
  String? incomingRelativePath;
  String? incomingSha256;
  String? incomingTempPath;
  bool isCompressed = false;

  /// The sender put the SHA-256 in `end` instead of the metadata.
  bool incomingHashInEnd = false;

  /// Set when the payload arrives as a streamed gzip; inflated per frame.
  WebRTCStreamInflater? incomingInflater;

  /// Compressed bytes received, and the total the sender's `end` reported.
  /// Finalization waits for both to match so the gzip trailer is not dropped.
  int incomingWireBytes = 0;
  int? expectedWireBytes;
  final webReceivedChunks = WebRTCBrowserReceiveBuffer();
  bool endSignalPending = false;
  final List<Uint8List> bufferedIncomingChunks = [];
  String? outgoingTransferId;

  /// The wait that a `receive_finalized` on this session may complete. Bound
  /// to the wait itself: another session may be sending under the same id.
  Completer<WebRTCTransferFinalization>? awaitingAck;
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

  /// Callbacks fired once when the data channel transitions to open, so
  /// waitUntilConnected can react to the event instead of discovering it on the
  /// next poll tick. Cleared as they fire.
  final List<void Function()> dataChannelOpenListeners = [];

  Completer<int>? transferAcceptanceCompleter;
  Completer<void>? cryptoHandshakeCompleter;
  SimpleKeyPair? pendingCryptoKeyPair;
  SimpleKeyPair? preGeneratedCryptoKeyPair;
  WebRTCAppLayerCryptoState? cryptoState;
  String? cryptoTransferId;
  int outgoingChunkIndex = 0;
  int incomingChunkIndex = 0;
  PlatformFile? hostedFile;

  /// Encrypted LAN socket fast path for the current transfer, one per side;
  /// see `lan/`. Null whenever the transfer is on the data channel.
  WebRTCLanSendLink? lanSend;

  /// The transfer whose LAN offer was already tried; one dial per transfer.
  String? lanOfferTriedTransferId;
  WebRTCLanRecvLink? lanRecv;
  WebRTCLanListener? lanListener;
  final BytesBuilder decryptedWriteBuffer = BytesBuilder(copy: false);

  /// Running SHA-256 over the incoming bytes, in file order. Only created when
  /// the sender supplied a checksum (or promised one in `end`) and the
  /// transfer is hashable on the fly —
  /// see `_startIncomingDigest`. Null means verification falls back to reading
  /// the saved file.
  WebRTCIncrementalDigest? incomingDigest;

  // Flow control & backpressure fields
  int pendingWriteBytes = 0;
  bool isSenderPaused = false;

  /// Receive-side backpressure thresholds, derived from [connectionProfile].
  /// Cached because they are consulted on every arriving frame, and the profile
  /// only changes when the connection route is (re)classified — [rxTunedProfile]
  /// records which profile the two marks were derived from.
  WebRTCConnectionProfile? rxTunedProfile;
  int rxHighWaterMark = 0;
  int rxLowWaterMark = 0;
  bool isPausedByRemote = false;
  Completer<void>? flowControlCompleter;

  /// Control messages queued but not yet handled, and their total length.
  int pendingControlMessages = 0;
  int pendingControlChars = 0;

  /// Ends an incoming connection whose peer never offers a file.
  Timer? idleIncomingTimer;

  // FIFO queue for sequential incoming message processing
  Future<void> incomingProcessingQueue = Future.value();
  Future<void> controlQueue = Future.value();
  Future<void> dataQueue = Future.value();

  /// Timestamp (millisecondsSinceEpoch) of the last progress listener
  /// notification fired for the incoming transfer. Used for 100ms throttle.
  int? lastProgressNotifyMs;
}

class WebRTCAppLayerCryptoState {
  WebRTCAppLayerCryptoState({
    required this.transferId,
    required this.encryptionKey,
    required this.encryptionKeyBytes,
    required this.authKey,
  });

  final String transferId;
  final SecretKey encryptionKey;

  /// Raw 32 bytes of [encryptionKey], captured at derive time. `extractBytes()`
  /// is async and was being awaited once per chunk purely to hand the key to a
  /// throwaway isolate.
  final Uint8List encryptionKeyBytes;

  final List<int> authKey;

  /// Worker pool that owns this key's cipher. Null on web, where isolates are
  /// unavailable and the inline path is used instead. Disposed together with
  /// the crypto state.
  WebRTCChunkCipher? cipherPool;
}
