import 'dart:async';
import 'dart:convert';
import 'dart:io' show File, Directory, IOSink, Platform, FileMode;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:typed_data';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'webrtc_signaling_service.dart';

import '../utils/web_file_saver.dart'
    if (dart.library.js_interop) '../utils/web_file_saver_web.dart'
    if (dart.library.io) '../utils/web_file_saver_io.dart';
import '../utils/compression_utils.dart';

import 'package:uuid/uuid.dart';
import 'package:drift/drift.dart' as d;
import 'package:unishare_app/core/services/history_service.dart';
import 'package:unishare_app/core/database/database.dart';

import 'package:get/get.dart';
import 'package:unishare_app/core/services/auth_service.dart';
import 'package:unishare_app/core/services/notification_service.dart';

class WebRTCManager extends GetxService {
  final AuthService? _auth;
  final FirebaseDatabase _db;
  WebRTCSignalingService? _signaling;
  RTCPeerConnection? _peerConnection;
  RTCDataChannel? _dataChannel;

  static WebRTCManager get to => Get.find<WebRTCManager>();

  WebRTCManager({
    AuthService? auth,
    WebRTCSignalingService? signaling,
    FirebaseDatabase? db,
  })
      : _auth = auth,
        _signaling = signaling,
        _db = db ?? FirebaseDatabase.instance;
  // Platform-specific network handling
  StreamSubscription? _networkSubscription;

  /// Handle network state changes across platforms
  Future<void> handleNetworkChange() async {
    // Fix #10: removed always-true stubs — real connectivity requires connectivity_plus.
    // If network is back and connection was lost, attempt ICE restart.
    if (_peerConnection != null) {
      // Only restart if connection is in a failed/disconnected state
      final connectionState = _peerConnection!.iceConnectionState;
      if (connectionState ==
              RTCIceConnectionState.RTCIceConnectionStateDisconnected ||
          connectionState ==
              RTCIceConnectionState.RTCIceConnectionStateFailed) {
        Get.log('WebRTC: Network may be restored, attempting ICE restart');
        await _restartIce();
      }
    }
  }

  /// Restart ICE connection for reconnection
  Future<void> _restartIce() async {
    if (_peerConnection == null) return;

    try {
      // Create new offer with ICE restart
      final offer = await _peerConnection!.createOffer({
        'iceRestart': true,
      });
      await _peerConnection!.setLocalDescription(offer);

      // Send new offer to remote peer
      if (_myDeviceId != null &&
          _remoteDeviceId != null &&
          _remoteUserId != null &&
          _activeTransferSessionId != null) {
        await _signaling
            ?.sendOffer(
                _remoteUserId!,
                _remoteDeviceId!,
                _myDeviceId!,
                _activeTransferSessionId!,
                {
          'sdp': offer.sdp,
          'sdpType': offer.type,
        });
      }
    } catch (e) {
      Get.log('WebRTC: Error restarting ICE: $e');
    }
  }

  /// Verify peer connection can be established on current platform
  Future<bool> verifyPeerConnectionSupport() async {
    try {
      // Attempt to create a test peer connection
      final testPc = await createPeerConnection(_config);
      await testPc.close();
      return true;
    } catch (e) {
      Get.log('WebRTC: Platform does not support peer connections: $e');
      return false;
    }
  }

  /// Check if platform requires specific network permissions
  bool requiresNetworkPermissions() {
    if (kIsWeb) return false;

    // Android requires INTERNET and ACCESS_NETWORK_STATE permissions
    if (Platform.isAndroid) return true;

    // iOS handles permissions automatically
    if (Platform.isIOS) return false;

    // Windows may require firewall approval
    if (Platform.isWindows) return true;

    return false;
  }

  @override
  void onInit() {
    super.onInit();
    final auth = _auth ?? Get.find<AuthService>();

    // Listen for auth state changes to initialize signaling
    _authSub = auth.userChanges.listen((user) {
      if (user != null && _signaling == null) {
        _signaling = WebRTCSignalingService(user.uid);
        if (_myDeviceId != null) {
          _signaling?.listen(_myDeviceId!);
        }
      } else if (user == null) {
        _signaling?.dispose();
        _signaling = null;
      }
    });

    final user = auth.currentUser;
    if (user != null) {
      _signaling = WebRTCSignalingService(user.uid);
    }
  }

  StreamSubscription? _authSub;
  // Fix #9: added TURN servers for networks where STUN alone fails (symmetric NAT)
  final Map<String, dynamic> _config = {
    'iceServers': [
      {'urls': 'stun:stun.l.google.com:19302'},
      {'urls': 'stun:stun1.l.google.com:19302'},
      {'urls': 'stun:stun2.l.google.com:19302'},
      {'urls': 'stun:stun.cloudflare.com:3478'},
      {
        'urls': [
          'turn:openrelay.metered.ca:80',
          'turn:openrelay.metered.ca:443',
          'turn:openrelay.metered.ca:443?transport=tcp',
        ],
        'username': 'openrelayproject',
        'credential': 'openrelayproject',
      },
    ],
    'iceTransportPolicy': 'all',
  };

  // Transfer State
  dynamic _fileSink; // IOSink on mobile, List<int> on web
  int _receivedBytes = 0;
  int _expectedSize = 0;
  String? _incomingFileName;
  bool _isCompressed = false; // Track if incoming file is compressed
  final List<int> _webReceivedChunks = [];

  /// Hard cap on incoming file size to prevent disk-exhaustion attacks.
  static const int _maxFileSizeBytes = 2 * 1024 * 1024 * 1024; // 2 GB


  // Buffering for race conditions
  final List<RTCIceCandidate> _queuedCandidates = [];

  final List<void Function(String transferId, double progress)>
      _progressListeners = [];
  final List<void Function(String transferId, int receivedBytes, int totalBytes)>
      _resumeListeners = [];
  final List<void Function(String transferId, int offset, int totalBytes)>
      _senderResumeListeners = [];
  final List<void Function(String path)> _fileReceivedListeners = [];
  final List<bool Function(String fileName, String deviceId, int size,
      String transferId, String? remoteUserId)> _incomingRequestHandlers = [];

  Map<String, dynamic>? _bufferedIncomingRequest;
  String? _incomingTransferId;

  void addProgressListener(
          void Function(String transferId, double progress) listener) =>
      _progressListeners.add(listener);
  void removeProgressListener(
          void Function(String transferId, double progress) listener) =>
      _progressListeners.remove(listener);

  void addResumeListener(void Function(
          String transferId, int receivedBytes, int totalBytes) listener) =>
      _resumeListeners.add(listener);
  void removeResumeListener(void Function(
          String transferId, int receivedBytes, int totalBytes) listener) =>
      _resumeListeners.remove(listener);

  void addSenderResumeListener(
          void Function(String transferId, int offset, int totalBytes)
              listener) =>
      _senderResumeListeners.add(listener);
  void removeSenderResumeListener(
          void Function(String transferId, int offset, int totalBytes)
              listener) =>
      _senderResumeListeners.remove(listener);

  void addFileReceivedListener(void Function(String path) listener) =>
      _fileReceivedListeners.add(listener);
  void removeFileReceivedListener(void Function(String path) listener) =>
      _fileReceivedListeners.remove(listener);

  void addIncomingFileRequestHandler(
      bool Function(String fileName, String deviceId, int size,
              String transferId, String? remoteUserId)
          handler) {
    _incomingRequestHandlers.add(handler);
    _tryFlushBufferedRequest();
  }
  void removeIncomingFileRequestHandler(
          bool Function(String fileName, String deviceId, int size,
                  String transferId, String? remoteUserId)
              handler) =>
      _incomingRequestHandlers.remove(handler);

  bool _dispatchIncomingRequest(Map<String, dynamic> request) {
    for (final handler in List.of(_incomingRequestHandlers)) {
      if (handler(
        request['fileName'],
        request['deviceId'],
        request['size'],
        request['transferId'],
        request['remoteUserId'],
      )) {
        return true;
      }
    }
    return false;
  }

  void _tryFlushBufferedRequest() {
    if (_bufferedIncomingRequest == null) return;
    Get.log('WebRTC: Flushing buffered incoming request');
    if (_dispatchIncomingRequest(_bufferedIncomingRequest!)) {
      _bufferedIncomingRequest = null;
    }
  }

  Completer<int>? _transferAcceptanceCompleter;

  String? _myDeviceId;
  String? _remoteDeviceId;
  String? _remoteUserId; // Added for cross-user support
  String? _remoteDisplayName; // Fix #11: human-readable name for history
  bool _isInitiator = false;
  int _autoAcceptRemaining = 0;
  String? _activeTransferSessionId;

  /// Pre-authorize the next incoming file to be auto-accepted.
  /// Call this when the user already agreed via an out-of-band dialog
  /// (e.g. the RTDB friend transfer request dialog).
  void setAutoAcceptNext() => _autoAcceptRemaining = 1;
  void setAutoAcceptForCount(int count) {
    if (count <= 0) return;
    _autoAcceptRemaining = count;
  }

  // Hosting state
  PlatformFile? _hostedFile;
  void setHostedFile(PlatformFile? file) => _hostedFile = file;

  RTCDataChannelState? get dataChannelState => _dataChannel?.state;

  /// Fix #8: use polling instead of overwriting onDataChannelState callback.
  Future<void> waitUntilConnected({int timeoutSeconds = 30}) async {
    if (_dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) return;

    final completer = Completer<void>();
    Timer? pollTimer;
    Timer? timeoutTimer;

    pollTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (_dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
        pollTimer?.cancel();
        timeoutTimer?.cancel();
        if (!completer.isCompleted) completer.complete();
      }
    });

    timeoutTimer = Timer(Duration(seconds: timeoutSeconds), () {
      pollTimer?.cancel();
      if (!completer.isCompleted) {
        completer.completeError(TimeoutException(
            'WebRTC connection timed out after ${timeoutSeconds}s'));
      }
    });

    return completer.future;
  }

  Future<void> init(String myDeviceId) async {
    _myDeviceId = myDeviceId;
    _isInitiator = false; // Reset

    // IMPORTANT: Set up callbacks BEFORE listen() to avoid race condition
    // where signals arrive before handlers are ready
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

    // Now start listening (after callbacks are ready)
    _signaling?.listen(myDeviceId);
    Get.log('WebRTC: Listening for signals on device $myDeviceId');
  }

  Future<void> startConnection(String targetDeviceId,
      {String? targetUserId, String? displayName, String? transferSessionId}) async {
    if (transferSessionId == null || transferSessionId.isEmpty) {
      throw Exception('Transfer session is required for signaling');
    }
    _activeTransferSessionId = transferSessionId;
    // Fix #3: reuse existing open connection if already connected to same peer
    if (_remoteDeviceId == targetDeviceId &&
        _peerConnection != null &&
        _dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
      Get.log('WebRTC: Reusing existing open connection to $targetDeviceId');
      _remoteDisplayName = displayName ?? _remoteDisplayName;
      return;
    }

    _remoteDeviceId = targetDeviceId;
    _remoteDisplayName = displayName; // Fix #11
    final auth = _auth ?? Get.find<AuthService>();
    _remoteUserId = targetUserId ?? auth.currentUser?.uid;
    _isInitiator = true; // We started this connection

    _peerConnection = null;
    _peerConnection = await createPeerConnection(_config);

    _peerConnection!.onConnectionState = (state) {
      Get.log('WebRTC: Connection state changed: $state');
    };
    _peerConnection!.onIceConnectionState = (state) {
      Get.log('WebRTC: ICE Connection state changed: $state');
    };
    _peerConnection!.onIceGatheringState = (state) {
      Get.log('WebRTC: ICE Gathering state changed: $state');
    };

    _dataChannel = await _peerConnection!.createDataChannel(
      'fileTransfer',
      RTCDataChannelInit(),
    );
    _setupDataChannel(_dataChannel!);

    _peerConnection!.onIceCandidate = (candidate) {
      if (_myDeviceId != null &&
          _remoteDeviceId != null &&
          _remoteUserId != null &&
          _activeTransferSessionId != null) {
        _signaling
            ?.sendCandidate(
                _remoteUserId!,
                _remoteDeviceId!,
                _myDeviceId!,
                _activeTransferSessionId!,
                {
          'candidate': candidate.candidate,
          'sdpMid': candidate.sdpMid,
          'sdpMLineIndex': candidate.sdpMLineIndex,
        });
      }
    };

    final offer = await _peerConnection!.createOffer();
    await _peerConnection!.setLocalDescription(offer);

    if (_myDeviceId != null &&
        _remoteDeviceId != null &&
        _remoteUserId != null &&
        _activeTransferSessionId != null) {
      await _signaling
          ?.sendOffer(
              _remoteUserId!,
              _remoteDeviceId!,
              _myDeviceId!,
              _activeTransferSessionId!,
              {
        'sdp': offer.sdp,
        'sdpType': offer.type,
      });
    }
  }

  Future<void> _handleOffer(RTCSessionDescription offer) async {
    await _peerConnection?.close();
    _peerConnection = null;
    _peerConnection = await createPeerConnection(_config);

    _peerConnection!.onConnectionState = (state) {
      Get.log('WebRTC: Connection state changed: $state');
    };
    _peerConnection!.onIceConnectionState = (state) {
      Get.log('WebRTC: ICE Connection state changed: $state');
    };
    _peerConnection!.onIceGatheringState = (state) {
      Get.log('WebRTC: ICE Gathering state changed: $state');
    };

    _peerConnection!.onDataChannel = (channel) {
      _setupDataChannel(channel);
    };

    _peerConnection!.onIceCandidate = (candidate) {
      // NOTE: For incoming offers, _remoteUserId must be set.
      // We need to extract senderId from the offer data in onOffer callback and set _remoteUserId there.
      // But _handleOffer doesn't take the full data map.
      // We will fix that by setting _remoteUserId in the onOffer callback in init().

      if (_myDeviceId != null &&
          _remoteDeviceId != null &&
          _remoteUserId != null &&
          _activeTransferSessionId != null) {
        _signaling
            ?.sendCandidate(
                _remoteUserId!,
                _remoteDeviceId!,
                _myDeviceId!,
                _activeTransferSessionId!,
                {
          'candidate': candidate.candidate,
          'sdpMid': candidate.sdpMid,
          'sdpMLineIndex': candidate.sdpMLineIndex,
        });
      }
    };

    await _peerConnection!.setRemoteDescription(offer);
    await _flushCandidateQueue(); // Flush candidates AFTER remote description is set
    final answer = await _peerConnection!.createAnswer();
    await _peerConnection!.setLocalDescription(answer);

    if (_myDeviceId != null &&
        _remoteDeviceId != null &&
        _remoteUserId != null &&
        _activeTransferSessionId != null) {
      await _signaling
          ?.sendAnswer(
              _remoteUserId!,
              _remoteDeviceId!,
              _myDeviceId!,
              _activeTransferSessionId!,
              {
        'sdp': answer.sdp,
        'sdpType': answer.type,
      });
    }
  }

  Future<void> _handleAnswer(RTCSessionDescription answer) async {
    if (_peerConnection == null) return;

    // Guard: if we already have a remote description (stable state),
    // this is a stale RTDB replay — ignore it.
    final existing = await _peerConnection!.getRemoteDescription();
    if (existing != null) {
      Get.log('WebRTC: Ignoring duplicate answer (already in stable state)');
      return;
    }

    await _peerConnection!.setRemoteDescription(answer);
    await _flushCandidateQueue();
  }

  Future<void> _handleRemoteCandidate(RTCIceCandidate candidate) async {
    if (_peerConnection == null) {
      Get.log('WebRTC: PC not ready, queueing candidate');
      _queuedCandidates.add(candidate);
      return;
    }

    try {
      // Check if remote description is set before adding candidate
      final remoteDesc = await _peerConnection!.getRemoteDescription();
      if (remoteDesc == null) {
        Get.log('WebRTC: Remote description not set, queueing candidate');
        _queuedCandidates.add(candidate);
        return;
      }

      await _peerConnection!.addCandidate(candidate);
      Get.log('WebRTC: Candidate added successfully');
    } catch (e) {
      Get.log('WebRTC: Error checking desc or adding candidate: $e');
      _queuedCandidates.add(candidate); // Fallback queue
    }
  }

  Future<void> _flushCandidateQueue() async {
    if (_queuedCandidates.isNotEmpty && _peerConnection != null) {
      Get.log('Flushing ${_queuedCandidates.length} queued candidates');
      for (var candidate in _queuedCandidates) {
        try {
          await _peerConnection!.addCandidate(candidate);
        } catch (e) {
          Get.log('WebRTC: Error flushing candidate: $e');
        }
      }
      _queuedCandidates.clear();
    }
  }

  Future<bool> _validateSession({
    required String senderUid,
    required String transferId,
    String? recipientDeviceId,
    String? senderDeviceIdFromSignal,
  }) async {
    try {
      final snap =
          await _db.ref('transfer_sessions/$senderUid/$transferId').get();
      if (!snap.exists || snap.value == null) return false;

      final data = Map<String, dynamic>.from(snap.value as Map);
      final recipientUid = data['recipientUid'] as String?;
      if (recipientUid == null) return false;

      final currentUid = (_auth ?? Get.find<AuthService>()).currentUser?.uid;
      if (currentUid == null || recipientUid != currentUid) return false;

      final expiresAt = data['expiresAt'] as int? ?? 0;
      if (expiresAt > 0 &&
          DateTime.now().millisecondsSinceEpoch > expiresAt) {
        return false;
      }

      final allowedRecipientDevice = data['recipientDeviceId'] as String?;
      if (allowedRecipientDevice != null &&
          recipientDeviceId != null &&
          allowedRecipientDevice != recipientDeviceId) {
        return false;
      }

      final expectedSenderDevice = data['senderDeviceId'] as String?;
      if (expectedSenderDevice != null &&
          senderDeviceIdFromSignal != null &&
          expectedSenderDevice != senderDeviceIdFromSignal) {
        return false;
      }

      return true;
    } catch (e) {
      Get.log('WebRTC: Session validation failed: $e');
      return false;
    }
  }

  Future<void> sendData({
    required String name,
    required int size,
    required Stream<List<int>> Function(int offset) createStream,
    String? transferId,
  }) async {
    if (_dataChannel == null ||
        _dataChannel!.state != RTCDataChannelState.RTCDataChannelOpen) {
      throw Exception('Data channel not open. Wait for connection.');
    }

    // Check if file should be compressed (only if starting from 0, complicates resume, so disable for now if resuming)
    // For simplicity, we stick to non-compressed for resumable transfers for this iteration,
    // OR we only compress if offset == 0. If resuming, we assume the file on disk is the compressed version?
    // No, we decompress on the fly.
    // Resuming compressed streams is hard. Let's disable compression for resumable transfers or
    // strictly resume on uncompressed bytes.
    // Given the complexity, let's disable compression validation for resume for now.
    final shouldCompress = CompressionUtils.shouldCompress(name) && size > 1024;

    // 1. Send Metadata (include compression flag and transfer ID)
    _dataChannel!.send(RTCDataChannelMessage(jsonEncode({
      'type': 'metadata',
      'id': transferId,
      'name': name,
      'size': size,
      'compressed': shouldCompress,
    })));

    Get.log('Metadata sent, waiting for acceptance...');

    // 2. Wait for Acceptance (returns offset)
    _transferAcceptanceCompleter = Completer<int>();
    int offset = 0;
    try {
      offset = await _transferAcceptanceCompleter!.future
          .timeout(const Duration(minutes: 1)); // 1 minute to accept
    } catch (e) {
      _transferAcceptanceCompleter = null;
      throw Exception('Transfer failed or timed out: $e');
    }
    _transferAcceptanceCompleter = null;

    if (offset > 0 && transferId != null) {
      for (final listener in List.of(_senderResumeListeners)) {
        listener(transferId, offset, size);
      }
    }

    Get.log('Transfer accepted (resuming from $offset), starting stream...');

    // 3. Stream Content in Chunks
    int sent = offset;
    const chunkSize = 16384; // 16KB

    // Re-create stream from offset
    final stream = createStream(offset);

    // Note: Compression and Resume.
    // If we use compression, the stream bytes != file bytes. offset is in "wire bytes" or "file bytes"?
    // If we compress, offset must be 0 to be safe, or we track compressed offset.
    // For now, if resumable (offset > 0), we skip compression or the receiver must handle it.
    // Protocol: If offset > 0, Sender sends RAW bytes from file offset. Receiver appends.
    // This implies we should NOT compress if we want simple file-based resume.
    // Or we only allow resume if !shouldCompress.
    // Let's force verify: if offset > 0, shouldCompress MUST be false (or ignored).

    // For this implementation: We only compress if offset == 0.
    // If we resume, we send raw bytes (implies the original transfer was also raw? or we can't resume compressed).
    // Let's assume for now we don't compress if we care about resume.

    await for (final chunk in stream) {
      // Logic for compression would go here
      final processedChunk =
          (shouldCompress && offset == 0) // Only compress if full transfer
              ? CompressionUtils.compress(chunk)
              : Uint8List.fromList(chunk);

      int chunkOffset = 0;
      while (chunkOffset < processedChunk.length) {
        final end = (chunkOffset + chunkSize < processedChunk.length)
            ? chunkOffset + chunkSize
            : processedChunk.length;
        final subChunk = processedChunk.sublist(chunkOffset, end);

        // Flow control
        while (_dataChannel!.bufferedAmount! > chunkSize * 20) {
          await Future.delayed(const Duration(milliseconds: 50));
        }

        _dataChannel!.send(
            RTCDataChannelMessage.fromBinary(Uint8List.fromList(subChunk)));
        chunkOffset = end;
        sent += subChunk.length;

        // Use double check to avoid division by zero
        if (size > 0) {
          final progressId = transferId ?? _activeTransferSessionId;
          if (progressId != null) {
            for (final listener in List.of(_progressListeners)) {
              listener(progressId, sent / size);
            }
          }
        }
      }
    }

    // 4. Signal End
    _dataChannel!.send(RTCDataChannelMessage(jsonEncode({'type': 'end'})));

    // Log History — Fix #11: use _remoteDisplayName if available
    try {
      final historyService = Get.find<HistoryService>();
      await historyService.addEntry(TransferHistoryTableCompanion.insert(
        id: transferId ?? const Uuid().v4(),
        fileName: name,
        fileSize: size,
        userOrDeviceName: _remoteDisplayName ?? _remoteDeviceId ?? 'Unknown',
        isSender: true,
        timestamp: DateTime.now(),
        status: 'completed',
      ));
    } catch (e) {
      Get.log('Error logging history: $e');
    }
  }

  void _setupDataChannel(RTCDataChannel channel) {
    _dataChannel = channel;
    Get.log('Data channel setup: ${channel.label}');

    void maybeSendData() async {
      if (channel.state == RTCDataChannelState.RTCDataChannelOpen &&
          _hostedFile != null) {
        Get.log('Data channel open, sending hosted file: ${_hostedFile?.name}');
        final fileToUpload = _hostedFile!;

        try {
          await sendData(
              name: fileToUpload.name,
              size: fileToUpload.size,
              createStream: (offset) {
                if (kIsWeb) {
                  // Web doesn't support seek easily in this setup without Blob slicing which is not exposed in PlatformFile directly easily
                  // Fallback to full stream for now on web or implement slice if possible
                  if (fileToUpload.readStream != null) {
                    return fileToUpload.readStream!;
                  }
                  return Stream.value(fileToUpload.bytes!.toList());
                } else {
                  return File(fileToUpload.path!).openRead(offset);
                }
              });
          _hostedFile = null; // Clear after sending
        } catch (e) {
          Get.log('Error sending hosted file: $e');
        }
      }
    }

    channel.onDataChannelState = (state) {
      Get.log('Data channel state changed: $state');
      maybeSendData();
    };

    maybeSendData(); // Check immediately

    channel.onMessage = (RTCDataChannelMessage message) async {
      if (!message.isBinary) {
        final data = jsonDecode(message.text);
        if (data['type'] == 'metadata') {
          _handleIncomingMetadata(data);
        } else if (data['type'] == 'end') {
          await _finalizeFile();
        } else if (data['type'] == 'accept') {
          _transferAcceptanceCompleter?.complete(data['offset'] ?? 0);
        } else if (data['type'] == 'reject') {
          _transferAcceptanceCompleter?.completeError('Rejected');
        }
      } else {
        _handleIncomingChunk(message.binary);
      }
    };
  }

  Future<void> _handleIncomingMetadata(Map<String, dynamic> data) async {
    // Sanitize filename to prevent path traversal
    _incomingFileName = _sanitizeFilename(data['name']);
    _expectedSize = data['size'] as int? ?? 0;
    _incomingTransferId = data['id'] as String?;
    _isCompressed = data['compressed'] ?? false;
    _receivedBytes = 0;

    // Security: Reject oversized transfers to prevent disk exhaustion.
    if (_expectedSize > _maxFileSizeBytes) {
      Get.log(
          'WebRTC: Rejecting transfer — size $_expectedSize exceeds cap $_maxFileSizeBytes');
      if (_dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
        _dataChannel!
            .send(RTCDataChannelMessage(jsonEncode({'type': 'reject'})));
      }
      _incomingFileName = null;
      _expectedSize = 0;
      return;
    }

    // Check for partial file to resume
    int partialSize = 0;
    if (!kIsWeb) {
      try {
        final dir = await getApplicationDocumentsDirectory();

        // Security: Check available disk space (Mock for now, or use a package like disk_space if added)
        // For strict real-world usage, add 'disk_space' package.
        // Here we just ensure we are not blindly writing.

        final tempPath = '${dir.path}/incoming_$_incomingFileName';
        final file = File(tempPath);
        if (await file.exists()) {
          partialSize = await file.length();
          if (partialSize > _expectedSize) {
            // Corruption or new file, restart
            partialSize = 0;
          } else if (partialSize == _expectedSize) {
            // Completed?
            // let's assume restart for now or handle as complete
            partialSize = 0;
          }
        }
      } catch (e) {
        partialSize = 0;
      }
    }
    _receivedBytes = partialSize;
    if (_receivedBytes > 0 &&
        _expectedSize > 0 &&
        _incomingTransferId != null) {
      for (final listener in List.of(_resumeListeners)) {
        listener(_incomingTransferId!, _receivedBytes, _expectedSize);
      }
      Get.log(
          'WebRTC: Resuming transfer at $_receivedBytes / $_expectedSize bytes');
    }

    Get.log('Incoming file: $_incomingFileName (compressed: $_isCompressed)');

    // Auto-accept if we initiated (pull), or were pre-authorized (friend transfer).
    if (_isInitiator || _autoAcceptRemaining > 0) {
      if (_autoAcceptRemaining > 0) {
        _autoAcceptRemaining -= 1;
      }
      Get.log('Auto-accepting requested file (pre-authorized)');
      acceptIncomingTransfer();
      return;
    }

    // Show local notification as fallback or alert
    try {
      if (Get.isRegistered<NotificationService>()) {
        Get.find<NotificationService>().showTransferNotification(
          title: 'Incoming Transfer',
          body: '$_incomingFileName is being shared with you',
        );
      }
    } catch (e) {
      Get.log('Error showing local notification: $e');
    }

    // Otherwise (Push/Upload), ask for permission
    if (_incomingTransferId != null) {
      final request = {
        'fileName': _incomingFileName,
        'deviceId': _remoteDeviceId ?? 'Unknown',
        'size': _expectedSize,
        'transferId': _incomingTransferId,
        'remoteUserId': _remoteUserId,
      };
      if (!_dispatchIncomingRequest(request)) {
        Get.log('WebRTC: No listener for incoming request, buffering...');
        _bufferedIncomingRequest = request;
      }
    }
  }

  void acceptIncomingTransfer() async {
    if (_incomingFileName == null) return;

    Get.log('Accepting transfer: $_incomingFileName');

    // Initialize Sink with append mode if resuming
    if (kIsWeb) {
      _webReceivedChunks.clear();
      _fileSink = true; // Flag that we are receiving
    } else {
      final dir = await getApplicationDocumentsDirectory();
      final tempPath = '${dir.path}/incoming_$_incomingFileName';
      final file = File(tempPath);
      // If _receivedBytes > 0, we are resuming
      _fileSink = file.openWrite(
          mode: _receivedBytes > 0 ? FileMode.append : FileMode.write);
    }

    // Send Accept Signal with offset
    if (_dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
      _dataChannel!.send(RTCDataChannelMessage(jsonEncode({
        'type': 'accept',
        'offset': _receivedBytes,
      })));
    }
  }

  void rejectIncomingTransfer() {
    Get.log('Rejecting transfer');
    _incomingFileName = null;
    _expectedSize = 0;
    _fileSink = null;

    if (_dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
      _dataChannel!.send(RTCDataChannelMessage(jsonEncode({'type': 'reject'})));
    }
  }

  void _handleIncomingChunk(Uint8List chunk) {
    if (_fileSink == null) return;

    if (kIsWeb) {
      _webReceivedChunks.addAll(chunk);
    } else {
      (_fileSink as IOSink).add(chunk);
    }

    _receivedBytes += chunk.length;
    if (_expectedSize > 0 && _incomingTransferId != null) {
      for (final listener in List.of(_progressListeners)) {
        listener(_incomingTransferId!, _receivedBytes / _expectedSize);
      }
    }
  }

  Future<void> _finalizeFile() async {
    String? savedPath;

    if (kIsWeb) {
      // Decompress if needed
      final finalData = _isCompressed
          ? CompressionUtils.decompress(_webReceivedChunks)
          : _webReceivedChunks;
      WebFileSaver.saveFile(finalData, _incomingFileName ?? 'file');
      _webReceivedChunks.clear();
      for (final listener in List.of(_fileReceivedListeners)) {
        listener('Browser Downloads');
      }
      savedPath = 'Browser Downloads';
    } else {
      final sink = _fileSink as IOSink?;
      await sink?.flush();
      await sink?.close();
      _fileSink = null; // Important: Clear sink before moving files

      Directory? downloadDir;
      try {
        if (Platform.isAndroid) {
          downloadDir = Directory('/storage/emulated/0/Download/UniShare');
        } else if (Platform.isIOS) {
          downloadDir = await getApplicationDocumentsDirectory();
        } else if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
          downloadDir = await getDownloadsDirectory();
          // Fallback to Documents if Downloads is unavailable
          downloadDir ??= await getApplicationDocumentsDirectory();
          downloadDir = Directory('${downloadDir.path}/UniShare');
        }
      } catch (e) {
        Get.log('Error getting downloads directory: $e');
        downloadDir = await getApplicationDocumentsDirectory();
      }

      if (downloadDir != null) {
        if (!await downloadDir.exists()) {
          await downloadDir.create(recursive: true);
        }
      }

      final dir = await getApplicationDocumentsDirectory();
      final tempPath = '${dir.path}/incoming_$_incomingFileName';

      // Use fallback if downloadDir failed
      final finalDir = downloadDir ?? dir;
      final finalPath = '${finalDir.path}/$_incomingFileName';

      // Decompress file if needed
      try {
        if (_isCompressed) {
          final compressedFile = File(tempPath);
          final compressedBytes = await compressedFile.readAsBytes();
          final decompressedBytes =
              CompressionUtils.decompress(compressedBytes);

          await File(finalPath).writeAsBytes(decompressedBytes);
          await compressedFile.delete(); // Clean up temp file
          for (final listener in List.of(_fileReceivedListeners)) {
            listener(finalPath);
          }
          savedPath = finalPath;
        } else {
          // Move the file
          final tempFile = File(tempPath);
          await tempFile.copy(finalPath);
          await tempFile.delete(); // cleanup temp
          for (final listener in List.of(_fileReceivedListeners)) {
            listener(finalPath);
          }
          savedPath = finalPath;
        }
      } catch (e) {
        Get.log('Error moving file to downloads: $e');
        // Fallback: keep it in app docs if move failed
        for (final listener in List.of(_fileReceivedListeners)) {
          listener(tempPath);
        }
        savedPath = tempPath;
      }
    }

    // Log History — Fix #11: use _remoteDisplayName if available
    try {
      final historyService = Get.find<HistoryService>();
      await historyService.addEntry(TransferHistoryTableCompanion.insert(
        id: const Uuid().v4(),
        fileName: _incomingFileName ?? 'unknown',
        fileSize: _expectedSize,
        userOrDeviceName: _remoteDisplayName ?? _remoteDeviceId ?? 'Unknown',
        isSender: false,
        timestamp: DateTime.now(),
        status: 'completed',
        filePath: d.Value<String?>(savedPath),
      ));
    } catch (e) {
      Get.log('Error logging history: $e');
    }

    _isCompressed = false;
  }

  void dispose() {
    _authSub?.cancel();
    _networkSubscription?.cancel();
    _peerConnection?.close();
    _signaling?.dispose();
  }

  String _sanitizeFilename(String name) {
    // 1. Remove path separators
    var sanitized = name.replaceAll('/', '_').replaceAll('\\', '_');

    // 2. Remove ".." to prevent traversal
    sanitized = sanitized.replaceAll('..', '');

    // 3. Keep only allowed characters (alphanumeric, dot, underscore, dash, space)
    // Adjust regex as needed strictly.
    sanitized = sanitized.replaceAll(RegExp(r'[^a-zA-Z0-9._\- ]'), '_');

    // 4. Ensure it's not empty or just special chars
    if (sanitized.trim().isEmpty) {
      sanitized = 'unnamed_file_${DateTime.now().millisecondsSinceEpoch}';
    }

    return sanitized;
  }
}
