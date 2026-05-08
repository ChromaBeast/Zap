part of 'discovery_service.dart';

extension DiscoveryServiceNearby on DiscoveryService {
  void _startWatchingNearbyInternal() {
    if (_auth.currentUser == null) return;

    final networkHintHash = AppResources.find<DeviceService>().currentNetworkHintHash;
    if (networkHintHash == null || networkHintHash.isEmpty) {
      _nearbySub?.cancel();
      _nearbySub = null;
      _activeNearbyNetworkHintHash = null;
      _clearNearbyPeersSafely();
      return;
    }

    if (_activeNearbyNetworkHintHash == networkHintHash && _nearbySub != null) {
      return;
    }

    _nearbySub?.cancel();
    _activeNearbyNetworkHintHash = networkHintHash;
    _nearbySub = _db.ref('discovery/$networkHintHash').onValue.listen((event) {
      nearbyPeers.assignAll(_parseNearbyPeers(event.snapshot));
    }, onError: (e) {
      AppResources.log(
          'Discovery: failed to watch nearby peers for $networkHintHash: $e');
      _clearNearbyPeersSafely();
    });
  }

  List<DiscoveryPeer> _parseNearbyPeers(DataSnapshot snapshot) {
    final raw = snapshot.value as Map?;
    if (raw == null) return const <DiscoveryPeer>[];

    final currentUid = _auth.currentUser?.uid;
    final peers = <DiscoveryPeer>[];

    for (final userEntry in raw.entries) {
      final deviceMap = userEntry.value;
      if (deviceMap is! Map) continue;

      for (final deviceEntry in deviceMap.entries) {
        final payloadRaw = deviceEntry.value;
        if (payloadRaw is! Map) continue;

        final payload = DiscoveryWindowPayload.fromMap(payloadRaw);
        if (payload.uid.isEmpty || payload.deviceId.isEmpty) continue;
        if (payload.uid == currentUid) continue;

        final peer = DiscoveryPeer.fromPayload(payload);
        if (peer.isExpired) continue;
        peers.add(peer);
      }
    }

    peers.sort((a, b) {
      final byName =
          a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase());
      if (byName != 0) return byName;
      final byUid = a.uid.compareTo(b.uid);
      return byUid != 0 ? byUid : a.deviceId.compareTo(b.deviceId);
    });

    return peers;
  }

  void stopWatchingNearby({bool clearPeers = true}) {
    _shouldWatchNearby = false;
    _nearbySub?.cancel();
    _nearbySub = null;
    _activeNearbyNetworkHintHash = null;
    if (clearPeers) {
      _clearNearbyPeersSafely();
    }
  }

  void _clearNearbyPeersSafely() {
    if (nearbyPeers.isEmpty) return;

    final binding = WidgetsBinding.instance;
    final schedulerPhase = SchedulerBinding.instance.schedulerPhase;
    final shouldDefer = schedulerPhase == SchedulerPhase.persistentCallbacks ||
        schedulerPhase == SchedulerPhase.postFrameCallbacks;

    if (shouldDefer) {
      binding.addPostFrameCallback((_) {
        if (nearbyPeers.isNotEmpty) {
          nearbyPeers.clear();
        }
      });
      return;
    }

    nearbyPeers.clear();
  }
}
