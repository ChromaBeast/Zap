part of 'webrtc_manager.dart';

extension WebRTCConnectionHandler on WebRTCManager {
  Future<void> handleNetworkChange() async {
    if (_peerConnection != null) {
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

  Future<void> _restartIce() async {
    if (_peerConnection == null) return;

    try {
      final offer = await _peerConnection!.createOffer({
        'iceRestart': true,
      });
      await _peerConnection!.setLocalDescription(offer);

      if (_myDeviceId != null &&
          _remoteDeviceId != null &&
          _remoteUserId != null &&
          _activeTransferSessionId != null) {
        await _signaling?.sendOffer(
          _remoteUserId!,
          _remoteDeviceId!,
          _myDeviceId!,
          _activeTransferSessionId!,
          {
            'sdp': offer.sdp,
            'sdpType': offer.type,
          },
        );
      }
    } catch (e) {
      Get.log('WebRTC: Error restarting ICE: $e');
    }
  }

  Future<bool> verifyPeerConnectionSupport() async {
    try {
      final testPc = await createPeerConnection(_config);
      await testPc.close();
      return true;
    } catch (e) {
      Get.log('WebRTC: Platform does not support peer connections: $e');
      return false;
    }
  }

  bool requiresNetworkPermissions() {
    if (kIsWeb) return false;
    if (Platform.isAndroid) return true;
    if (Platform.isIOS) return false;
    if (Platform.isWindows) return true;
    return false;
  }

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
    _isInitiator = false;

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

    _signaling?.listen(myDeviceId);
    Get.log('WebRTC: Listening for signals on device $myDeviceId');
  }

  Future<void> startConnection(String targetDeviceId,
      {String? targetUserId, String? displayName, String? transferSessionId}) async {
    if (transferSessionId == null || transferSessionId.isEmpty) {
      throw Exception('Transfer session is required for signaling');
    }
    _activeTransferSessionId = transferSessionId;
    if (_remoteDeviceId == targetDeviceId &&
        _peerConnection != null &&
        _dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
      Get.log('WebRTC: Reusing existing open connection to $targetDeviceId');
      _remoteDisplayName = displayName ?? _remoteDisplayName;
      return;
    }

    _remoteDeviceId = targetDeviceId;
    _remoteDisplayName = displayName;
    final auth = _auth ?? Get.find<AuthService>();
    _remoteUserId = targetUserId ?? auth.currentUser?.uid;
    _isInitiator = true;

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
        _signaling?.sendCandidate(
          _remoteUserId!,
          _remoteDeviceId!,
          _myDeviceId!,
          _activeTransferSessionId!,
          {
            'candidate': candidate.candidate,
            'sdpMid': candidate.sdpMid,
            'sdpMLineIndex': candidate.sdpMLineIndex,
          },
        );
      }
    };

    final offer = await _peerConnection!.createOffer();
    await _peerConnection!.setLocalDescription(offer);

    if (_myDeviceId != null &&
        _remoteDeviceId != null &&
        _remoteUserId != null &&
        _activeTransferSessionId != null) {
      await _signaling?.sendOffer(
        _remoteUserId!,
        _remoteDeviceId!,
        _myDeviceId!,
        _activeTransferSessionId!,
        {
          'sdp': offer.sdp,
          'sdpType': offer.type,
        },
      );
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
                if (fileToUpload.readStream != null) {
                  return fileToUpload.readStream!;
                }
                return Stream.value(fileToUpload.bytes!.toList());
              } else {
                return File(fileToUpload.path!).openRead(offset);
              }
            },
          );
          _hostedFile = null;
        } catch (e) {
          Get.log('Error sending hosted file: $e');
        }
      }
    }

    channel.onDataChannelState = (state) {
      Get.log('Data channel state changed: $state');
      maybeSendData();
    };

    maybeSendData();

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
}
