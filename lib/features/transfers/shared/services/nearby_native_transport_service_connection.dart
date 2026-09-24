part of 'nearby_native_transport_service.dart';

extension NearbyNativeTransportServiceConnection on NearbyNativeTransportService {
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
    if (status == Status.CONNECTED) {
      _connectedEndpoints.add(id);
      _connectionWaiters.remove(id)?.complete(true);
      return;
    }
    _connectedEndpoints.remove(id);
    _connectionWaiters.remove(id)?.complete(false);
  }

  void _onDisconnected(String id) {
    _connectedEndpoints.remove(id);
  }


  Future<bool> _ensureConnected(LocalNearbyPeer peer) async {
    if (_connectedEndpoints.contains(peer.address)) {
      return true;
    }
    final waiter = _connectionWaiters[peer.address] ??= Completer<bool>();
    if (!waiter.isCompleted) {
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
    if (!Platform.isAndroid) return false;
    final sdk = (await DeviceInfoPlugin().androidInfo).version.sdkInt;
    final locationGranted = sdk >= 33 ||
        (await Permission.locationWhenInUse.request()).isGranted;
    final bluetoothPermissions = sdk >= 31
        ? <Permission>[
            Permission.bluetoothAdvertise,
            Permission.bluetoothConnect,
            Permission.bluetoothScan,
          ]
        : <Permission>[Permission.bluetooth];
    final bluetoothResults = await bluetoothPermissions.request();
    final nearbyWifiGranted = sdk < 32 ||
        (await Permission.nearbyWifiDevices.request()).isGranted;
    final locationEnabled = sdk >= 33 ||
        await Permission.location.serviceStatus.isEnabled;
    final bluetoothEnabled = await Permission.bluetooth.serviceStatus.isEnabled;
    return locationGranted &&
        bluetoothResults.values.every((status) => status.isGranted) &&
        nearbyWifiGranted &&
        locationEnabled &&
        bluetoothEnabled;
  }
}
