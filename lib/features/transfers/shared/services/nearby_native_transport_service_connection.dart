part of 'nearby_native_transport_service.dart';

extension NearbyNativeTransportServiceConnection
    on NearbyNativeTransportService {
  void _onEndpointFound(String id, String endpointName, String serviceId) {
    final peer = _peerFromEndpoint(id, endpointName);
    if (peer == null) {
      return;
    }
    _peerCache[id] = peer;
    _refreshPeers();
  }

  void _onEndpointLost(String? id) {
    if (id == null || id.isEmpty) return;
    _peerCache.remove(id);
    _connectedEndpoints.remove(id);
    _refreshPeers();
  }

  void _onConnectionInitiated(String id, ConnectionInfo info) {
    if (_isExclusive && !_admitExclusive(id)) {
      Zap.log('NearbyNativeTransport: refusing $id, point-to-point is busy');
      unawaited(_nearby.rejectConnection(id));
      return;
    }
    _peerCache[id] ??= LocalNearbyPeer(
      uid: '',
      displayName: 'Nearby Device',
      deviceId: '',
      publicKey: 'nearby-native',
      expiresAt: DateTime.now().add(const Duration(minutes: 5)),
      address: id,
      port: 0,
      visibility: 'nearby',
    );
    _nearby.acceptConnection(
      id,
      onPayLoadRecieved: _onPayloadReceived,
      onPayloadTransferUpdate: _onPayloadTransferUpdate,
    );
  }

  void _onConnectionResult(String id, Status status) {
    _logConnectResult(id, status);
    if (status == Status.CONNECTED) {
      _connectedEndpoints.add(id);
      _connectionWaiters.remove(id)?.complete(true);
      unawaited(_sendHello(id));
      unawaited(_pauseRadios());
      return;
    }
    _connectedEndpoints.remove(id);
    _connectionWaiters.remove(id)?.complete(false);
    unawaited(_resumeRadios());
  }

  void _onDisconnected(String id) {
    _connectedEndpoints.remove(id);
    _approvedEndpoints.remove(id);
    _forgetEndpointDigests(id);
    unawaited(_resumeRadios());
    // Transfers that were still in flight on this endpoint can no longer finish.
    for (final entry in _outgoingTransfers.entries
        .where((entry) => entry.value.endpointId == id)
        .toList()) {
      _outgoingTransfers.remove(entry.key);
      unawaited(_failOutgoing(
          entry.value, 'The connection to the other device was lost.'));
    }
    // A fully received file may still be waiting for the user to accept it.
    for (final meta in _incomingMetas.values
        .where((meta) =>
            meta.endpointId == id &&
            !_incomingCompletedPayloads.contains(meta.payloadId))
        .toList()) {
      unawaited(_abandonIncoming(
          meta.payloadId, 'The connection to the other device was lost.'));
    }
  }

  Future<bool> _ensureConnected(LocalNearbyPeer peer) async {
    if (_connectedEndpoints.contains(peer.address)) {
      return true;
    }
    if (_isExclusive && !await _freeForExclusive(peer.address)) {
      Zap.log('NearbyNativeTransport: another link is in use, not connecting');
      return false;
    }
    final waiter = _connectionWaiters[peer.address] ??= Completer<bool>();
    if (!waiter.isCompleted) {
      _radio.connectClocks[peer.address] = Stopwatch()..start();
      try {
        await _nearby.requestConnection(
          _endpointNameFor(
            uid: _authService.currentUser!.uid,
            deviceId: _deviceService.currentDeviceId ?? 'unknown',
            displayName: _authService.currentUser!.displayName ??
                _authService.currentUser!.email?.split('@').first ??
                'Zap',
          ),
          peer.address,
          onConnectionInitiated: _onConnectionInitiated,
          onConnectionResult: _onConnectionResult,
          onDisconnected: _onDisconnected,
        );
      } catch (error) {
        _connectionWaiters.remove(peer.address);
        Zap.log('NearbyNativeTransport: requestConnection failed: $error');
        return false;
      }
    }
    try {
      return await waiter.future.timeout(const Duration(seconds: 6));
    } catch (_) {
      _connectionWaiters.remove(peer.address);
      return false;
    }
  }

  Future<bool> _ensurePermissions() async {
    // start() runs again on every app resume. A permanently denied request
    // returns at once and resumes the app, so prompting each time loops.
    final blocker = _prompted
        ? await _permissions.check()
        : await _permissions.request();
    _prompted = true;
    lastBlocker = blocker;
    if (blocker != NearbyBlocker.none) {
      Zap.log('NearbyNativeTransport: not starting, $blocker');
    }
    return blocker == NearbyBlocker.none;
  }
}
