import 'dart:async';
import 'dart:convert';
import 'dart:io' show File, IOSink;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:typed_data';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'webrtc_signaling_service.dart';

import '../utils/web_file_saver.dart'
    if (dart.library.js_interop) '../utils/web_file_saver_web.dart'
    if (dart.library.io) '../utils/web_file_saver_io.dart';
import '../utils/compression_utils.dart';

import 'package:get/get.dart';
import 'package:unishare_app/core/services/auth_service.dart';

class WebRTCManager extends GetxService {
  WebRTCSignalingService? _signaling;
  RTCPeerConnection? _peerConnection;
  RTCDataChannel? _dataChannel;
  
  static WebRTCManager get to => Get.find<WebRTCManager>();

  WebRTCManager([WebRTCSignalingService? signaling]) : _signaling = signaling;

  @override
  void onInit() {
    super.onInit();
    final auth = Get.find<AuthService>();
    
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
  
  // Buffering for race conditions
  final List<RTCIceCandidate> _queuedCandidates = [];

  void Function(double progress)? onProgress;
  void Function(String path)? onFileReceived;
  
  void Function(String fileName, String deviceId, int size)?
      _onIncomingFileRequest;

  Map<String, dynamic>? _bufferedIncomingRequest;

  set onIncomingFileRequest(void Function(String, String, int)? value) {
    _onIncomingFileRequest = value;
    if (value != null && _bufferedIncomingRequest != null) {
      Get.log('WebRTC: Flushing buffered incoming request');
      value(
        _bufferedIncomingRequest!['fileName'],
        _bufferedIncomingRequest!['deviceId'],
        _bufferedIncomingRequest!['size'],
      );
      _bufferedIncomingRequest = null;
    }
  }

  Completer<bool>? _transferAcceptanceCompleter;


  String? _myDeviceId;
  String? _remoteDeviceId;
  bool _isInitiator = false;

  // Hosting state
  PlatformFile? _hostedFile;
  void setHostedFile(PlatformFile? file) => _hostedFile = file;

  RTCDataChannelState? get dataChannelState => _dataChannel?.state;

  Future<void> waitUntilConnected({int timeoutSeconds = 15}) async {
    final completer = Completer<void>();
    Timer? timer;

    void check() {
      if (_dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
        timer?.cancel();
        if (!completer.isCompleted) completer.complete();
      }
    }

    // Initial check
    check();

    if (!completer.isCompleted) {
      // Setup listener
      _dataChannel!.onDataChannelState = (state) {
        if (state == RTCDataChannelState.RTCDataChannelOpen) {
          if (!completer.isCompleted) completer.complete();
        }
      };

      timer = Timer(Duration(seconds: timeoutSeconds), () {
        if (!completer.isCompleted) {
          completer
              .completeError(TimeoutException('WebRTC connection timed out'));
        }
      });
    }

    return completer.future;
  }

  Future<void> init(String myDeviceId) async {
    _myDeviceId = myDeviceId;
    _isInitiator = false; // Reset

    // IMPORTANT: Set up callbacks BEFORE listen() to avoid race condition
    // where signals arrive before handlers are ready
    _signaling?.onOffer = (data) async {
      Get.log('WebRTC: Received offer from ${data['senderDeviceId']}');
      _remoteDeviceId = data['senderDeviceId'];
      final offer = RTCSessionDescription(data['sdp'], data['sdpType']);
      await _handleOffer(offer);
    };

    _signaling?.onAnswer = (data) async {
      Get.log('WebRTC: Received answer');
      final answer = RTCSessionDescription(data['sdp'], data['sdpType']);
      await _handleAnswer(answer);
    };

    _signaling?.onIceCandidate = (data) async {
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

  Future<void> startConnection(String targetDeviceId) async {
    _remoteDeviceId = targetDeviceId;
    _isInitiator = true; // We started this connection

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

    // Removed early flush

    _dataChannel = await _peerConnection!.createDataChannel(
      'fileTransfer',
      RTCDataChannelInit(),
    );
    _setupDataChannel(_dataChannel!);

    _peerConnection!.onIceCandidate = (candidate) {
      if (_myDeviceId != null && _remoteDeviceId != null) {
        _signaling?.sendCandidate(_remoteDeviceId!, _myDeviceId!, {
          'candidate': candidate.candidate,
          'sdpMid': candidate.sdpMid,
          'sdpMLineIndex': candidate.sdpMLineIndex,
        });
      }
    };

    final offer = await _peerConnection!.createOffer();
    await _peerConnection!.setLocalDescription(offer);

    if (_myDeviceId != null && _remoteDeviceId != null) {
      await _signaling?.sendOffer(_remoteDeviceId!, _myDeviceId!, {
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

    // Removed early flush

    _peerConnection!.onDataChannel = (channel) {
      _setupDataChannel(channel);
    };

    _peerConnection!.onIceCandidate = (candidate) {
      if (_myDeviceId != null && _remoteDeviceId != null) {
        _signaling?.sendCandidate(_remoteDeviceId!, _myDeviceId!, {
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

    if (_myDeviceId != null && _remoteDeviceId != null) {
      await _signaling?.sendAnswer(_remoteDeviceId!, _myDeviceId!, {
        'sdp': answer.sdp,
        'sdpType': answer.type,
      });
    }
  }

  Future<void> _handleAnswer(RTCSessionDescription answer) async {
    await _peerConnection!.setRemoteDescription(answer);
    await _flushCandidateQueue(); // Important: Flush candidates after answer is set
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

  Future<void> sendData(Stream<List<int>> stream, String name, int size) async {
    if (_dataChannel == null ||
        _dataChannel!.state != RTCDataChannelState.RTCDataChannelOpen) {
      throw Exception('Data channel not open. Wait for connection.');
    }

    // Check if file should be compressed
    final shouldCompress = CompressionUtils.shouldCompress(name) && size > 1024;

    // 1. Send Metadata (include compression flag)
    _dataChannel!.send(RTCDataChannelMessage(jsonEncode({
      'type': 'metadata',
      'name': name,
      'size': size,
      'compressed': shouldCompress,
    })));

    Get.log(
        'Metadata sent (compressed: $shouldCompress), waiting for acceptance...');

    // 2. Wait for Acceptance
    _transferAcceptanceCompleter = Completer<bool>();
    try {
      final accepted = await _transferAcceptanceCompleter!.future
          .timeout(const Duration(minutes: 1)); // 1 minute to accept

      if (!accepted) {
        throw Exception('Transfer rejected by receiver');
      }
    } catch (e) {
      _transferAcceptanceCompleter = null;
      throw Exception('Transfer failed or timed out: $e');
    }
    _transferAcceptanceCompleter = null;

    Get.log('Transfer accepted, starting stream...');

    // 3. Stream Content in Chunks (with optional compression)
    int sent = 0;
    const chunkSize = 16384; // 16KB

    await for (final chunk in stream) {
      // Compress chunk if enabled
      final processedChunk = shouldCompress
          ? CompressionUtils.compress(chunk)
          : Uint8List.fromList(chunk);
      
      int offset = 0;
      while (offset < processedChunk.length) {
        final end = (offset + chunkSize < processedChunk.length)
            ? offset + chunkSize
            : processedChunk.length;
        final subChunk = processedChunk.sublist(offset, end);

        // Flow control: wait if buffer is full
        while (_dataChannel!.bufferedAmount! > chunkSize * 20) {
          await Future.delayed(const Duration(milliseconds: 50));
        }

        _dataChannel!.send(
            RTCDataChannelMessage.fromBinary(Uint8List.fromList(subChunk)));
        offset = end;
        sent += subChunk.length;
        onProgress?.call(sent / size);
      }
    }

    // 4. Signal End
    _dataChannel!.send(RTCDataChannelMessage(jsonEncode({'type': 'end'})));
  }

  void _setupDataChannel(RTCDataChannel channel) {
    _dataChannel = channel;
    Get.log('Data channel setup: ${channel.label}');

    void maybeSendData() async {
      if (channel.state == RTCDataChannelState.RTCDataChannelOpen &&
          _hostedFile != null) {
        Get.log('Data channel open, sending hosted file: ${_hostedFile?.name}');
        final fileToUpload = _hostedFile!;
        final stream = kIsWeb
            ? fileToUpload.readStream ??
                Stream.value(fileToUpload.bytes!.toList())
            : File(fileToUpload.path!).openRead();

        try {
          await sendData(stream, fileToUpload.name, fileToUpload.size);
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
          _transferAcceptanceCompleter?.complete(true);
        } else if (data['type'] == 'reject') {
          _transferAcceptanceCompleter?.complete(false);
        }
      } else {
        _handleIncomingChunk(message.binary);
      }
    };
  }

  Future<void> _handleIncomingMetadata(Map<String, dynamic> data) async {
    _incomingFileName = data['name'];
    _expectedSize = data['size'];
    _isCompressed = data['compressed'] ?? false;
    _receivedBytes = 0;

    Get.log('Incoming file: $_incomingFileName (compressed: $_isCompressed)');

    // If we initiated the connection (Pull/Download), auto-accept
    if (_isInitiator) {
      Get.log('Auto-accepting requested file (Initiator)');
      acceptIncomingTransfer();
      return;
    }

    // Otherwise (Push/Upload), ask for permission
    if (_onIncomingFileRequest != null) {
      _onIncomingFileRequest!(
          _incomingFileName!, _remoteDeviceId ?? 'Unknown', _expectedSize);
    } else {
      Get.log('WebRTC: No listener for incoming request, buffering...');
      _bufferedIncomingRequest = {
        'fileName': _incomingFileName,
        'deviceId': _remoteDeviceId ?? 'Unknown',
        'size': _expectedSize,
      };
    }
  }

  void acceptIncomingTransfer() async {
    if (_incomingFileName == null) return;

    Get.log('Accepting transfer: $_incomingFileName');

    // Initialize Sink
    if (kIsWeb) {
      _webReceivedChunks.clear();
      _fileSink = true; // Flag that we are receiving
    } else {
      final dir = await getApplicationDocumentsDirectory();
      final tempPath = '${dir.path}/incoming_$_incomingFileName';
      final file = File(tempPath);
      _fileSink = file.openWrite();
    }

    // Send Accept Signal
    if (_dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
      _dataChannel!.send(RTCDataChannelMessage(jsonEncode({'type': 'accept'})));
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
    if (_expectedSize > 0) {
      onProgress?.call(_receivedBytes / _expectedSize);
    }
  }

  Future<void> _finalizeFile() async {
    if (kIsWeb) {
      // Decompress if needed
      final finalData = _isCompressed
          ? CompressionUtils.decompress(_webReceivedChunks)
          : _webReceivedChunks;
      WebFileSaver.saveFile(finalData, _incomingFileName ?? 'file');
      _webReceivedChunks.clear();
      onFileReceived?.call('Browser Downloads');
    } else {
      final sink = _fileSink as IOSink?;
      await sink?.flush();
      await sink?.close();
      
      final dir = await getApplicationDocumentsDirectory();
      final tempPath = '${dir.path}/incoming_$_incomingFileName';

      // Decompress file if needed
      if (_isCompressed) {
        final compressedFile = File(tempPath);
        final compressedBytes = await compressedFile.readAsBytes();
        final decompressedBytes = CompressionUtils.decompress(compressedBytes);
        final finalPath = '${dir.path}/$_incomingFileName';
        await File(finalPath).writeAsBytes(decompressedBytes);
        await compressedFile.delete(); // Clean up temp file
        onFileReceived?.call(finalPath);
      } else {
        final finalPath = '${dir.path}/$_incomingFileName';
        await File(tempPath).rename(finalPath);
        onFileReceived?.call(finalPath);
      }
    }
    _fileSink = null;
    _isCompressed = false;
  }

  void dispose() {
    _authSub?.cancel();
    _peerConnection?.close();
    _signaling?.dispose();
  }
}
