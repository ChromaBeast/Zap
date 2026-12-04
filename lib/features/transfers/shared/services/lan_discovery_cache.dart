part of 'lan_discovery_service.dart';

extension LanDiscoveryCache on LanDiscoveryService {
  Future<void> _saveEndpointsToCache(
      Map<String, LanDiscoveredEndpoint> endpoints) async {
    try {
      final raw = _storage.read(LanDiscoveryService._cacheKey)
          as Map<dynamic, dynamic>?;
      final map =
          raw != null ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
      for (final entry in endpoints.entries) {
        map[entry.key] = entry.value.toJson();
      }
      await _storage.write(LanDiscoveryService._cacheKey, map);
    } catch (error) {
      Zap.log('LanDiscovery: cache batch save failed: $error');
    }
  }

  void _loadCachedEndpoints() {
    try {
      final raw = _storage.read(LanDiscoveryService._cacheKey)
          as Map<dynamic, dynamic>?;
      if (raw == null || raw.isEmpty) return;
      final now = DateTime.now();
      final loaded = <String, LanDiscoveredEndpoint>{};
      raw.forEach((key, value) {
        try {
          final endpoint =
              LanDiscoveredEndpoint.fromJson(Map<dynamic, dynamic>.from(value));
          if (now.difference(endpoint.discoveredAt) <=
              LanDiscoveryService.endpointCacheTtl) {
            loaded[key as String] = endpoint;
          }
        } catch (_) {}
      });
      if (loaded.isNotEmpty) {
        resolvedEndpoints.assignAll(loaded);
      }
    } catch (error) {
      Zap.log('LanDiscovery: load cache failed: $error');
    }
  }

  LanDiscoveredEndpoint? cachedEndpointForDevice(
    String ownerUid,
    String deviceId, {
    Duration maxAge = LanDiscoveryService.endpointCacheTtl,
  }) {
    final live = resolvedEndpointForDevice(ownerUid, deviceId);
    if (live != null) return live;
    try {
      final raw = _storage.read(LanDiscoveryService._cacheKey)
          as Map<dynamic, dynamic>?;
      if (raw == null) return null;
      final entry = raw[LanDiscoveryService._endpointKey(ownerUid, deviceId)];
      if (entry == null) return null;
      final endpoint =
          LanDiscoveredEndpoint.fromJson(Map<dynamic, dynamic>.from(entry));
      if (DateTime.now().difference(endpoint.discoveredAt) > maxAge) {
        raw.remove(LanDiscoveryService._endpointKey(ownerUid, deviceId));
        unawaited(_storage.write(LanDiscoveryService._cacheKey, raw));
        return null;
      }
      return endpoint;
    } catch (error) {
      Zap.log('LanDiscovery: cachedEndpoint lookup failed: $error');
      return null;
    }
  }

  Future<void> purgeCachedEndpoint(String ownerUid, String deviceId) async {
    resolvedEndpoints
        .remove(LanDiscoveryService._endpointKey(ownerUid, deviceId));
    try {
      final raw = _storage.read(LanDiscoveryService._cacheKey)
          as Map<dynamic, dynamic>?;
      if (raw != null) {
        raw.remove(LanDiscoveryService._endpointKey(ownerUid, deviceId));
        await _storage.write(LanDiscoveryService._cacheKey, raw);
      }
    } catch (error) {
      Zap.log('LanDiscovery: purgeCachedEndpoint failed: $error');
    }
  }
}
