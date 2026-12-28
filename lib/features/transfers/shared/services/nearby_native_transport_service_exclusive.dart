part of 'nearby_native_transport_service.dart';

/// Mutable bookkeeping for strategy handling and diagnostics.
class _NearbyRadioState {
  String? endpointName;

  /// Stands in for the account and device ids in the public endpoint name.
  /// New on every start, so it cannot be used to follow this device.
  String? tag;

  /// True while advertising/discovery are stopped for a live exclusive link.
  bool paused = false;
  final Map<int, Stopwatch> payloadClocks = {};
  final Map<String, Stopwatch> connectClocks = {};

  /// Time since an endpoint last delivered any part of a file.
  final Map<String, Stopwatch> fileClocks = {};
}

/// Strategy-dependent behaviour. `P2P_POINT_TO_POINT` allows a single
/// connection, so extra links are refused or replaced, and the radios are
/// released while linked (Nearby advises this for connection speed).
extension NearbyNativeTransportServiceExclusive
    on NearbyNativeTransportService {
  Strategy get strategy => _strategy;

  bool get _isExclusive => _strategy == Strategy.P2P_POINT_TO_POINT;

  Future<void> _startRadios(String endpointName) async {
    _radio.endpointName = endpointName;
    _radio.paused = false;
    await _nearby.stopAdvertising();
    await _nearby.stopDiscovery();
    await _nearby.startAdvertising(
      endpointName,
      _strategy,
      onConnectionInitiated: _onConnectionInitiated,
      onConnectionResult: _onConnectionResult,
      onDisconnected: _onDisconnected,
      serviceId: NearbyNativeTransportService._serviceId,
    );
    await _nearby.startDiscovery(
      endpointName,
      _strategy,
      onEndpointFound: _onEndpointFound,
      onEndpointLost: _onEndpointLost,
      serviceId: NearbyNativeTransportService._serviceId,
    );
    Zap.log('NearbyNativeTransport: radios up, strategy=${_strategy.name}');
  }

  Future<void> _pauseRadios() async {
    if (!_isExclusive || _radio.paused) return;
    _radio.paused = true;
    try {
      await _nearby.stopDiscovery();
      await _nearby.stopAdvertising();
    } catch (error) {
      Zap.log('NearbyNativeTransport: pausing radios failed: $error');
    }
  }

  Future<void> _resumeRadios() async {
    final name = _radio.endpointName;
    if (!_isExclusive || !_radio.paused || !_started || name == null) return;
    if (_connectedEndpoints.isNotEmpty) return;
    try {
      await _startRadios(name);
    } catch (error) {
      Zap.log('NearbyNativeTransport: resuming radios failed: $error');
    }
  }

  bool _endpointBusy(String id) =>
      _outgoingTransfers.values.any((t) => t.endpointId == id) ||
      _incomingMetas.values.any((m) => m.endpointId == id) ||
      _offers.outgoing.values.any((o) => o.endpointId == id) ||
      _offers.incoming.containsKey(id) ||
      _offers.approved[id]?.isNotEmpty == true;

  /// Admits an incoming connection from [id]. Returns false when a different
  /// endpoint is mid-transfer; idle ones are dropped to make room.
  bool _admitExclusive(String id) {
    for (final other in _connectedEndpoints.where((e) => e != id).toList()) {
      if (_endpointBusy(other)) return false;
      _connectedEndpoints.remove(other);
      unawaited(_nearby.disconnectFromEndpoint(other));
    }
    return true;
  }

  /// Makes room to connect to [id]; false means another link is in use and the
  /// caller should fall through to the next route.
  Future<bool> _freeForExclusive(String id) async {
    final pending = _connectionWaiters.entries
        .any((e) => e.key != id && !e.value.isCompleted);
    if (pending) return false;
    for (final other in _connectedEndpoints.where((e) => e != id).toList()) {
      if (_endpointBusy(other)) return false;
      _connectedEndpoints.remove(other);
      try {
        await _nearby.disconnectFromEndpoint(other);
      } catch (error) {
        Zap.log('NearbyNativeTransport: disconnect failed: $error');
      }
    }
    return true;
  }

  /// The plugin exposes no bandwidth/medium callbacks, so a test run's medium
  /// is judged from these timings: connect latency and per-payload throughput.
  void _trackPayloadSpeed(PayloadTransferUpdate update) {
    final clocks = _radio.payloadClocks;
    if (update.status == PayloadStatus.IN_PROGRESS) {
      clocks.putIfAbsent(update.id, Stopwatch.new).start();
      return;
    }
    final clock = clocks.remove(update.id);
    if (clock == null || update.status != PayloadStatus.SUCCESS) return;
    final seconds = clock.elapsedMilliseconds / 1000;
    final mbps =
        seconds <= 0 ? 0.0 : update.totalBytes / (1024 * 1024) / seconds;
    Zap.log('NearbyNativeTransport: payload ${update.id} done, '
        'strategy=${_strategy.name}, bytes=${update.totalBytes}, '
        'seconds=${seconds.toStringAsFixed(2)}, '
        'MiB/s=${mbps.toStringAsFixed(2)}');
  }

  void _logConnectResult(String id, Status status) {
    final clock = _radio.connectClocks.remove(id);
    Zap.log('NearbyNativeTransport: connection $id ${status.name}, '
        'strategy=${_strategy.name}'
        '${clock == null ? '' : ', connectMs=${clock.elapsedMilliseconds}'}');
  }
}
