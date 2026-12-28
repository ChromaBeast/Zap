part of 'lan_discovery_service.dart';

/// The stored endpoint map after adding [endpoints]: entries past the cache
/// lifetime, any that do not parse, and any past the size limit are dropped
/// so it cannot grow.
@visibleForTesting
Map<String, dynamic> mergeLanEndpointCache(
  Map<dynamic, dynamic>? stored,
  Map<String, LanDiscoveredEndpoint> endpoints,
  DateTime now,
) {
  final merged = <String, dynamic>{};
  for (final entry in (stored ?? const <dynamic, dynamic>{}).entries) {
    final total = merged.length + endpoints.length;
    if (total >= LanDiscoveryService.maxOwnEndpoints) break;
    final value = entry.value;
    if (value is! Map) continue;
    try {
      final endpoint =
          LanDiscoveredEndpoint.fromJson(Map<dynamic, dynamic>.from(value));
      if (endpoint.host.isEmpty || endpoint.port <= 0) continue;
      final age = now.difference(endpoint.discoveredAt);
      if (age <= LanDiscoveryService.endpointCacheTtl) {
        merged['${entry.key}'] = value;
      }
    } catch (error) {
      Zap.log('LanDiscovery: dropped a cache entry: ${error.runtimeType}');
    }
  }
  for (final entry in endpoints.entries) {
    merged[entry.key] = entry.value.toJson();
  }
  return merged;
}

extension LanDiscoveryCache on LanDiscoveryService {
  Future<void> _saveEndpointsToCache(
      Map<String, LanDiscoveredEndpoint> endpoints) async {
    try {
      final raw = _storage.read(LanDiscoveryService._cacheKey)
          as Map<dynamic, dynamic>?;
      await _storage.write(
        LanDiscoveryService._cacheKey,
        mergeLanEndpointCache(raw, endpoints, DateTime.now()),
      );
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
