import 'package:flutter_webrtc/flutter_webrtc.dart';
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

  void _setupDataChannel(RTCDataChannel channel) {
    channel.onMessage = (RTCDataChannelMessage message) {
      // Handle file chunks here
      print(
        'Received data: ${message.isBinary ? "${message.binary.length} bytes" : message.text}',
      );
    };
  }

  void dispose() {
    _peerConnection?.close();
    _signaling.dispose();
  }
}
