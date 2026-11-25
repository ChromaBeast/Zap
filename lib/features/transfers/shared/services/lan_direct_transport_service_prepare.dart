part of 'lan_direct_transport_service.dart';

class PreparedLanConnection {
  PreparedLanConnection._(this.deviceId, this.socket, this._reader) {
    // A write to a peer that has gone away fails only on `done`, and flush()
    // then never completes. Observe it so sends fail instead of hanging.
    socket.done.then((_) {}, onError: _markBroken);
    // A peer that closes cleanly leaves `done` pending while flush() waits
    // forever; the read side seeing the close is the reliable signal.
    _reader.peerGone.then((_) {}, onError: _markBroken);
    _failure.future.ignore();
  }

  void _markBroken(Object error) {
    _broken = true;
    if (!_failure.isCompleted) _failure.completeError(error);
  }

  final String deviceId;

  /// Protocol version agreed in the hello exchange.
  int version = LanDirectTransportService._helloVersion;

  /// The receiver accepted this socket but will serve it only after another
  /// sender's batch.
  bool queued = false;
  final Socket socket;
  final _SocketReader _reader;
  final _failure = Completer<void>();
  bool _broken = false;
  bool _disposed = false;

  /// Waits for [operation], failing as soon as the connection breaks.
  Future<void> guard(Future<void> operation) =>
      Future.any([operation, _failure.future]);

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _reader.close();
    if (_broken) {
      socket.destroy();
      return;
    }
    try {
      await guard(socket.flush());
      await guard(socket.close());
    } catch (_) {
      socket.destroy();
    }
  }
}

extension LanDirectTransportServicePrepare on LanDirectTransportService {
  Future<PreparedLanConnection?> prepareDeviceConnection(
    DeviceModel device, {
    LanDiscoveredEndpoint? endpoint,
    Duration connectTimeout = const Duration(seconds: 4),
  }) async {
    if (!canAttemptDevice(device, sameAccount: true)) return null;
    final host = endpoint?.host ?? device.ipAddress;
    final port = endpoint?.port ?? device.lanDirectPort;
    if (host == null || host.isEmpty || port == null || port <= 0) return null;
    final socket = await Socket.connect(host, port, timeout: connectTimeout);
    // Control frames are tiny and each one waits for a reply; Nagle would
    // hold them back for a delayed ACK on every file.
    socket.setOption(SocketOption.tcpNoDelay, true);
    final reader = _SocketReader(socket);
    final prepared = PreparedLanConnection._(device.id, socket, reader);
    try {
      await _writeFrame(socket, {
        'type': 'hello',
        'version': LanDirectTransportService._helloVersion,
        'maxVersion': LanDirectTransportService._protocolVersion,
        'senderUid': _authService.currentUser?.uid,
        'senderDeviceId': _deviceService.currentDeviceId,
        'targetDeviceId': device.id,
      });
      final hello = await reader.readFrame(
        timeout: LanDirectTransportService._frameTimeout,
      );
      if (hello['accepted'] != true) {
        await prepared.dispose();
        return null;
      }
      if (hello['senderDeviceId'] != device.id) {
        throw StateError('Device ID mismatch. Connected to wrong device.');
      }
      final agreed = (hello['version'] as num?)?.toInt() ??
          LanDirectTransportService._helloVersion;
      prepared.version = agreed.clamp(LanDirectTransportService._helloVersion,
          LanDirectTransportService._protocolVersion);
      prepared.queued = hello['queuePosition'] != null;
      return prepared;
    } catch (_) {
      await prepared.dispose();
      rethrow;
    }
  }
}
