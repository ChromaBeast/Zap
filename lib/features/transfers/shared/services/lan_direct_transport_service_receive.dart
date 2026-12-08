part of 'lan_direct_transport_service.dart';

extension LanDirectTransportServiceReceive on LanDirectTransportService {
  Future<void> _handleIncomingSocket(Socket socket) async {
    socket.setOption(SocketOption.tcpNoDelay, true);
    final reader = _SocketReader(socket);
    try {
      final hello = await reader.readFrame(
        timeout: LanDirectTransportService._frameTimeout,
      );
      final clientNonce = await _admitHello(socket, hello);
      if (clientNonce == null) return;
      // The uid in the hello is only a claim: the sender is admitted once it
      // proves it can read this device's key, which only this account can.
      if (!await _authenticateSender(socket, reader, hello, clientNonce)) {
        return;
      }
      // Reserved before replying, so concurrent hellos cannot all see a free
      // slot and overrun the limit while their replies are being written.
      final reserved = _tryReserveIncomingSlot();
      final queuePosition = reserved ? 0 : _incomingQueue.length + 1;
      await _writeFrame(socket, {
        'accepted': true,
        'senderDeviceId': _deviceService.currentDeviceId,
        'version': _negotiatedVersion(hello),
        if (queuePosition > 0) 'queuePosition': queuePosition,
      });

      if (!reserved) await _acquireIncomingSlot();
      try {
        await _receiveOffers(socket, reader, hello);
      } finally {
        _releaseIncomingSlot();
      }
    } catch (error) {
      Zap.log('LanDirectTransport: incoming socket failed: $error');
    } finally {
      reader.close();
      try {
        await _socketFlush(socket);
        await socket.close();
      } catch (error) {
        Zap.log('LanDirectTransport: closing incoming socket failed: $error');
        socket.destroy();
      }
      _disposeLanEncryption(socket);
    }
  }

  /// Checks the hello and the admission policy. Writes the refusal and returns
  /// null when the sender is turned away, else its client nonce.
  Future<Uint8List?> _admitHello(Socket socket, LanSocketFrame hello) async {
    final helloVersion = (hello['version'] as num?)?.toInt() ?? 0;
    if (hello.type != 'hello' ||
        helloVersion < LanDirectTransportService._helloVersion ||
        helloVersion > LanDirectTransportService._protocolVersion ||
        hello['targetDeviceId'] != _deviceService.currentDeviceId) {
      await _writeFrame(socket, {
        'accepted': false,
        'senderDeviceId': _deviceService.currentDeviceId,
        'reason': 'invalid_lan_handshake',
      });
      return null;
    }
    final admission = TransferAdmissionService.resolve().evaluateIncoming(
      senderUid: hello['senderUid'] as String?,
      recipientUid: _authService.currentUser?.uid,
      targetDeviceId: hello['targetDeviceId'] as String?,
      currentDeviceId: _deviceService.currentDeviceId,
    );
    final clientNonce = LanDirectAuth.decodeNonce(hello['clientNonce']);
    final refusal = !admission.shouldAutoAccept
        ? admission.reason
        : (hello['authVersion'] != 1 || clientNonce == null)
            ? 'lan_auth_required'
            : null;
    if (refusal != null) {
      await _writeFrame(socket, {
        'accepted': false,
        'senderDeviceId': _deviceService.currentDeviceId,
        'reason': refusal,
      });
      return null;
    }
    return clientNonce;
  }

  int _negotiatedVersion(LanSocketFrame hello) {
    final helloVersion = (hello['version'] as num?)?.toInt() ?? 0;
    final offered = (hello['maxVersion'] as num?)?.toInt() ?? helloVersion;
    return (offered > helloVersion ? offered : helloVersion)
        .clamp(helloVersion, LanDirectTransportService._protocolVersion);
  }

  Future<void> _receiveOffers(
    Socket socket,
    _SocketReader reader,
    LanSocketFrame hello,
  ) async {
    while (true) {
      final frame = await reader.readFrame(
        timeout: const Duration(minutes: 10),
      );
      final senderDeviceId = hello['senderDeviceId'] as String?;
      if (frame.type == 'file_offer') {
        await _receiveSingle(socket, reader, frame,
            senderDeviceId: senderDeviceId);
      } else if (frame.type == 'bundle_offer') {
        await _receiveBundle(socket, reader, frame,
            senderDeviceId: senderDeviceId);
      } else {
        break; // batch_complete, or a frame this version does not know
      }
    }
  }
}

extension LanDirectTransportServiceReceiverAuth on LanDirectTransportService {
  /// Proves this device holds its key, checks the sender proves the same and
  /// switches the socket to encrypted records. False (and nothing more is
  /// sent) when the sender's proof is missing or wrong.
  Future<bool> _authenticateSender(
    Socket socket,
    _SocketReader reader,
    LanSocketFrame hello,
    Uint8List clientNonce,
  ) async {
    final serverNonce = LanDirectAuth.newNonce();
    final senderDeviceId = hello['senderDeviceId'] as String? ?? '';
    final targetDeviceId = hello['targetDeviceId'] as String? ?? '';
    Uint8List proofFor(String label) => LanDirectAuth.proof(
          _localAuthKey,
          label: label,
          clientNonce: clientNonce,
          serverNonce: serverNonce,
          senderDeviceId: senderDeviceId,
          targetDeviceId: targetDeviceId,
        );
    await _writeFrame(socket, {
      'type': 'auth_challenge',
      'senderDeviceId': _deviceService.currentDeviceId,
      'serverNonce': base64Encode(serverNonce),
      'proof': base64Encode(proofFor(LanDirectAuth.receiverLabel)),
    });
    final response = await reader.readFrame(
      timeout: LanDirectTransportService._frameTimeout,
    );
    if (response.type != 'auth_response' ||
        !LanDirectAuth.proofMatches(
            proofFor(LanDirectAuth.senderLabel), response['proof'])) {
      Zap.log('LanDirectTransport: sender failed authentication, '
          'closing $senderDeviceId');
      return false;
    }
    final keys = await LanDirectAuth.streamKeys(_localAuthKey,
        clientNonce: clientNonce, serverNonce: serverNonce);
    _enableLanEncryption(socket, reader,
        sendKey: keys.toSender, receiveKey: keys.toReceiver);
    return true;
  }
}
