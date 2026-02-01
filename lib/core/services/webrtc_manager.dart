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

import 'package:get/get.dart';
import 'auth_service.dart';

class WebRTCManager extends GetxService {
  WebRTCSignalingService? _signaling;
  RTCPeerConnection? _peerConnection;
  RTCDataChannel? _dataChannel;
  
  static WebRTCManager get to => Get.find<WebRTCManager>();

  WebRTCManager([WebRTCSignalingService? signaling]) : _signaling = signaling;

  @override
  void onInit() {
    super.onInit();
    if (_signaling == null) {
      final auth = Get.find<AuthService>();
      final user = auth.currentUser;
      if (user != null) {
        _signaling = WebRTCSignalingService(user.uid);
      }
    }
  }
  final Map<String, dynamic> _config = {
    'iceServers': [
      {'urls': 'stun:stun.l.google.com:19302'},
    ],
  };

  // Transfer State
  dynamic _fileSink; // IOSink on mobile, List<int> on web
  int _receivedBytes = 0;
  int _expectedSize = 0;
  String? _incomingFileName;
  final List<int> _webReceivedChunks = [];

  void Function(double progress)? onProgress;
  void Function(String path)? onFileReceived;


  String? _myDeviceId;
  String? _remoteDeviceId;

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
    _signaling?.listen(myDeviceId);

    _signaling?.onOffer = (data) async {
      _remoteDeviceId = data['senderDeviceId'];
      final offer = RTCSessionDescription(data['sdp'], data['sdpType']);
      await _handleOffer(offer);
    };

    _signaling?.onAnswer = (data) async {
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
  }

  Future<void> startConnection(String targetDeviceId) async {
    _remoteDeviceId = targetDeviceId;

    await _peerConnection?.close();
    _peerConnection = await createPeerConnection(_config);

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
    _peerConnection = await createPeerConnection(_config);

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
  }

  Future<void> _handleRemoteCandidate(RTCIceCandidate candidate) async {
    await _peerConnection!.addCandidate(candidate);
  }

  Future<void> sendData(Stream<List<int>> stream, String name, int size) async {
    if (_dataChannel == null ||
        _dataChannel!.state != RTCDataChannelState.RTCDataChannelOpen) {
      throw Exception('Data channel not open. Wait for connection.');
    }

    // 1. Send Metadata
    _dataChannel!.send(RTCDataChannelMessage(jsonEncode({
      'type': 'metadata',
      'name': name,
      'size': size,
    })));

    // 2. Stream Content in Chunks
    int sent = 0;
    const chunkSize = 16384; // 16KB

    await for (final chunk in stream) {
      // Flow control: wait if buffer is full
      while (_dataChannel!.bufferedAmount! > chunkSize * 20) {
        await Future.delayed(const Duration(milliseconds: 50));
      }

      _dataChannel!
          .send(RTCDataChannelMessage.fromBinary(Uint8List.fromList(chunk)));
      sent += chunk.length;
      onProgress?.call(sent / size);
    }

    // 3. Signal End
    _dataChannel!.send(RTCDataChannelMessage(jsonEncode({'type': 'end'})));
  }

  void _setupDataChannel(RTCDataChannel channel) {
    _dataChannel = channel;

    channel.onDataChannelState = (state) {
      if (state == RTCDataChannelState.RTCDataChannelOpen &&
          _hostedFile != null) {
        // If we are hosting a file and someone connected, send it!
        final stream = kIsWeb
            ? _hostedFile!.readStream ??
                Stream.value(_hostedFile!.bytes!.toList())
            : File(_hostedFile!.path!).openRead();

        sendData(stream, _hostedFile!.name, _hostedFile!.size);
      }
    };

    channel.onMessage = (RTCDataChannelMessage message) async {
      if (!message.isBinary) {
        final data = jsonDecode(message.text);
        if (data['type'] == 'metadata') {
          _handleIncomingMetadata(data);
        } else if (data['type'] == 'end') {
          await _finalizeFile();
        }
      } else {
        _handleIncomingChunk(message.binary);
      }
    };
  }

  Future<void> _handleIncomingMetadata(Map<String, dynamic> data) async {
    _incomingFileName = data['name'];
    _expectedSize = data['size'];
    _receivedBytes = 0;

    if (kIsWeb) {
      _webReceivedChunks.clear();
      _fileSink = true; // Flag that we are receiving
    } else {
      final dir = await getApplicationDocumentsDirectory();
      final tempPath = '${dir.path}/incoming_$_incomingFileName';
      final file = File(tempPath);
      _fileSink = file.openWrite();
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
      WebFileSaver.saveFile(_webReceivedChunks, _incomingFileName ?? 'file');
      _webReceivedChunks.clear();
      onFileReceived?.call('Browser Downloads');
    } else {
      final sink = _fileSink as IOSink?;
      await sink?.flush();
      await sink?.close();
      
      final dir = await getApplicationDocumentsDirectory();
      final path = '${dir.path}/incoming_$_incomingFileName';
      onFileReceived?.call(path);
    }
    _fileSink = null;
  }

  void dispose() {
    _peerConnection?.close();
    _signaling?.dispose();
  }
}
