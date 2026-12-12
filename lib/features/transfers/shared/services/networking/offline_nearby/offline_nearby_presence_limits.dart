/// Bounds applied to presence datagrams, which any LAN host can forge.
class OfflineNearbyPresenceLimits {
  const OfflineNearbyPresenceLimits._();

  /// Most peers kept in the discovery cache; the oldest is dropped first.
  static const maxCachedPeers = 64;

  /// A peer may claim to stay visible for at most this long from now
  /// (discovery window plus grace, rounded up).
  static const maxExpiryAhead = Duration(minutes: 2);

  static const maxIdLength = 128;
  static const maxPublicKeyLength = 256;
  static const maxDisplayNameLength = 64;

  /// Returns a usable expiry, or null when [expiresAtMs] is missing, already
  /// past, or not a plain number. Far-future values are capped, not rejected.
  static DateTime? clampExpiry(Object? expiresAtMs, {DateTime? now}) {
    if (expiresAtMs is! num || !expiresAtMs.isFinite) return null;
    final at = now ?? DateTime.now();
    final max = at.add(maxExpiryAhead);
    final ms = expiresAtMs.toInt();
    if (ms <= at.millisecondsSinceEpoch) return null;
    if (ms >= max.millisecondsSinceEpoch) return max;
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }

  /// A string field within [maxLength], or null when the value is not a
  /// non-empty string of that size.
  static String? boundedString(Object? value, int maxLength) {
    if (value is! String || value.isEmpty || value.length > maxLength) {
      return null;
    }
    return value;
  }

  /// A valid TCP port, or null.
  static int? port(Object? value) {
    if (value is! num || !value.isFinite) return null;
    final p = value.toInt();
    return p > 0 && p <= 65535 ? p : null;
  }

  /// Inserts [key] into [cache] and evicts the oldest entries beyond
  /// [maxCachedPeers]. Re-inserting a key refreshes its age.
  static void insertCapped<V>(
    Map<String, V> cache,
    String key,
    V value, {
    int max = maxCachedPeers,
  }) {
    cache.remove(key);
    cache[key] = value;
    while (cache.length > max) {
      cache.remove(cache.keys.first);
    }
  }
}
