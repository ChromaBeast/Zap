part of 'discovery_service.dart';

Future<String?> _fetchNetworkHintFromServer(String deviceId) async {
  final data =
      await zapInvokeFunction(null, 'GetNetworkHint', {'deviceId': deviceId});
  return data is Map ? data['networkHintHash'] as String? : null;
}

extension DiscoveryServiceNetworkHint on DiscoveryService {
  /// The discovery bucket for this network, issued by the server from the
  /// public address it sees. The local hash is only a cache key: it is a bare
  /// hash of the LAN prefix, so anyone could compute it and list the bucket.
  Future<String?> _resolveDiscoveryNetworkHint() async {
    final deviceService = Zap.find<DeviceService>();
    final localKey = deviceService.currentNetworkHintHash;
    final deviceId = deviceService.currentDeviceId;
    if (localKey == null ||
        localKey.isEmpty ||
        deviceId == null ||
        deviceId.isEmpty) {
      return null;
    }

    final cached = _serverNetworkHint;
    final fetchedAt = _serverNetworkHintFetchedAt;
    if (cached != null &&
        fetchedAt != null &&
        _serverNetworkHintLocalKey == localKey &&
        DateTime.now().difference(fetchedAt) <
            DiscoveryService._serverNetworkHintTtl) {
      return cached;
    }

    try {
      final hint = await _fetchNetworkHint(deviceId);
      if (hint == null || hint.isEmpty) return null;
      _serverNetworkHint = hint;
      _serverNetworkHintLocalKey = localKey;
      _serverNetworkHintFetchedAt = DateTime.now();
      return hint;
    } catch (e) {
      Zap.log('Discovery: failed to fetch network hint: $e');
      return null;
    }
  }
}
