part of 'lan_direct_transport_service.dart';

class PreparedLanConnection {
  PreparedLanConnection._(this.deviceId, this.socket, this._reader);

  final String deviceId;
  final Socket socket;
  final _SocketReader _reader;
  bool _disposed = false;

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _reader.close();
    await socket.flush();
    await socket.close();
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
    final reader = _SocketReader(socket);
    final prepared = PreparedLanConnection._(device.id, socket, reader);
    try {
      await _writeFrame(socket, {
        'type': 'hello',
        'version': LanDirectTransportService._protocolVersion,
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
      return prepared;
    } catch (_) {
      await prepared.dispose();
      rethrow;
    }
  }
}
