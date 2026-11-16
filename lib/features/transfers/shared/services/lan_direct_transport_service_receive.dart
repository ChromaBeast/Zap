part of 'lan_direct_transport_service.dart';

extension LanDirectTransportServiceReceive on LanDirectTransportService {
  Future<void> _handleIncomingSocket(Socket socket) async {
    socket.setOption(SocketOption.tcpNoDelay, true);
    final reader = _SocketReader(socket);
    try {
      final hello = await reader.readFrame(
        timeout: LanDirectTransportService._frameTimeout,
      );
      final helloVersion = (hello['version'] as num?)?.toInt() ?? 0;
      final offered = (hello['maxVersion'] as num?)?.toInt() ?? helloVersion;
      if (hello.type != 'hello' ||
          helloVersion < LanDirectTransportService._helloVersion ||
          helloVersion > LanDirectTransportService._protocolVersion ||
          hello['targetDeviceId'] != _deviceService.currentDeviceId) {
        await _writeFrame(socket, {
          'accepted': false,
          'senderDeviceId': _deviceService.currentDeviceId,
          'reason': 'invalid_lan_handshake',
        });
        return;
      }
      final admission = TransferAdmissionService.resolve().evaluateIncoming(
        senderUid: hello['senderUid'] as String?,
        recipientUid: _authService.currentUser?.uid,
        targetDeviceId: hello['targetDeviceId'] as String?,
        currentDeviceId: _deviceService.currentDeviceId,
      );
      if (!admission.shouldAutoAccept) {
        await _writeFrame(socket, {
          'accepted': false,
          'senderDeviceId': _deviceService.currentDeviceId,
          'reason': admission.reason,
        });
        return;
      }
      // Reserved before replying, so concurrent hellos cannot all see a free
      // slot and overrun the limit while their replies are being written.
      final reserved = _tryReserveIncomingSlot();
      final queuePosition = reserved ? 0 : _incomingQueue.length + 1;
      await _writeFrame(socket, {
        'accepted': true,
        'senderDeviceId': _deviceService.currentDeviceId,
        'version': (offered > helloVersion ? offered : helloVersion)
            .clamp(helloVersion, LanDirectTransportService._protocolVersion),
        if (queuePosition > 0) 'queuePosition': queuePosition,
      });

      if (!reserved) await _acquireIncomingSlot();
      try {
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
      } finally {
        _releaseIncomingSlot();
      }
    } catch (error) {
      Zap.log('LanDirectTransport: incoming socket failed: $error');
    } finally {
      reader.close();
      await socket.flush();
      await socket.close();
    }
  }
}
