import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:path_provider/path_provider.dart';
import 'webrtc_signaling_service.dart';

class WebRTCManager {
  final WebRTCSignalingService _signaling;
  RTCPeerConnection? _peerConnection;
  RTCDataChannel? _dataChannel;
  final Map<String, dynamic> _config = {
    'iceServers': [
      {'urls': 'stun:stun.l.google.com:19302'},
    ],
  };

  // Transfer State
  File? _incomingFile;
  IOSink? _fileSink;
  int _receivedBytes = 0;
  int _expectedSize = 0;
  String? _incomingFileName;

  void Function(double progress)? onProgress;
  void Function(String path)? onFileReceived;

  WebRTCManager(this._signaling);

  Future<void> init() async {
    _signaling.listen();

    _signaling.onOffer = (data) async {
      final offer = RTCSessionDescription(data['sdp'], data['sdpType']);
      await _handleOffer(data['senderId'], offer);
    };

    _signaling.onAnswer = (data) async {
      final answer = RTCSessionDescription(data['sdp'], data['sdpType']);
      await _handleAnswer(answer);
    };

    _signaling.onIceCandidate = (data) async {
      final candidate = RTCIceCandidate(
        data['candidate'],
        data['sdpMid'],
        data['sdpMLineIndex'],
      );
      await _handleRemoteCandidate(candidate);
    };
  }

  Future<void> startConnection(String peerId) async {
    _peerConnection = await createPeerConnection(_config);

    _dataChannel = await _peerConnection!.createDataChannel(
      'fileTransfer',
      RTCDataChannelInit(),
    );
    _setupDataChannel(_dataChannel!);

    _peerConnection!.onIceCandidate = (candidate) {
      _signaling.sendCandidate(peerId, {
        'candidate': candidate.candidate,
        'sdpMid': candidate.sdpMid,
        'sdpMLineIndex': candidate.sdpMLineIndex,
      });
    };

    final offer = await _peerConnection!.createOffer();
    await _peerConnection!.setLocalDescription(offer);

    await _signaling.sendOffer(peerId, {
      'sdp': offer.sdp,
      'sdpType': offer.type,
    });
  }

  Future<void> _handleOffer(String peerId, RTCSessionDescription offer) async {
    _peerConnection = await createPeerConnection(_config);

    _peerConnection!.onDataChannel = (channel) {
      _setupDataChannel(channel);
    };

    _peerConnection!.onIceCandidate = (candidate) {
      _signaling.sendCandidate(peerId, {
        'candidate': candidate.candidate,
        'sdpMid': candidate.sdpMid,
        'sdpMLineIndex': candidate.sdpMLineIndex,
      });
    };

    await _peerConnection!.setRemoteDescription(offer);
    final answer = await _peerConnection!.createAnswer();
    await _peerConnection!.setLocalDescription(answer);

    await _signaling.sendAnswer(peerId, {
      'sdp': answer.sdp,
      'sdpType': answer.type,
    });
  }

  Future<void> _handleAnswer(RTCSessionDescription answer) async {
    await _peerConnection!.setRemoteDescription(answer);
  }

  Future<void> _handleRemoteCandidate(RTCIceCandidate candidate) async {
    await _peerConnection!.addCandidate(candidate);
  }

  Future<void> sendFile(File file) async {
    if (_dataChannel == null ||
        _dataChannel!.state != RTCDataChannelState.RTCDataChannelOpen) {
      throw Exception('Data channel not open');
    }

    final name = file.uri.pathSegments.last;
    final size = await file.length();

    // 1. Send Metadata
    _dataChannel!.send(RTCDataChannelMessage(jsonEncode({
      'type': 'metadata',
      'name': name,
      'size': size,
    })));

    // 2. Stream File in Chunks
    final stream = file.openRead();
    int sent = 0;
    const chunkSize = 16384; // 16KB chunks for better stability

    await for (final chunk in stream) {
      // Flow control: wait if buffer is full
      while (_dataChannel!.bufferedAmount! > chunkSize * 10) {
        await Future.delayed(const Duration(milliseconds: 20));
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

    final dir = await getApplicationDocumentsDirectory();
    final tempPath = '${dir.path}/incoming_${_incomingFileName}';
    _incomingFile = File(tempPath);
    _fileSink = _incomingFile!.openWrite();
  }

  void _handleIncomingChunk(Uint8List chunk) {
    if (_fileSink != null) {
      _fileSink!.add(chunk);
      _receivedBytes += chunk.length;
      if (_expectedSize > 0) {
        onProgress?.call(_receivedBytes / _expectedSize);
      }
    }
  }

  Future<void> _finalizeFile() async {
    await _fileSink?.flush();
    await _fileSink?.close();
    _fileSink = null;

    if (_incomingFile != null) {
      onFileReceived?.call(_incomingFile!.path);
      _incomingFile = null;
    }
  }

  void dispose() {
    _peerConnection?.close();
    _signaling.dispose();
  }
}
