/// Ids this device has already handled, each remembered for [lifetime].
///
/// A recorded nearby request stays decryptable for as long as its friend
/// session lives, because its keys come from static identities, the session
/// secret and the request id. Refusing a repeated id is what stops a replay.
class NearbyUsedIds {
  NearbyUsedIds({
    this.lifetime = const Duration(hours: 24),
    this.maxEntries = 512,
    Map<String, int>? saved,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    if (saved != null) _expiryById.addAll(saved);
  }

  /// Rebuilds from [toJson], dropping anything malformed.
  factory NearbyUsedIds.fromJson(Object? json, {DateTime Function()? clock}) {
    final saved = <String, int>{};
    if (json is Map) {
      json.forEach((key, value) {
        if (key is String && value is int) saved[key] = value;
      });
    }
    return NearbyUsedIds(saved: saved, clock: clock);
  }

  final Duration lifetime;
  final int maxEntries;
  final DateTime Function() _clock;
  final Map<String, int> _expiryById = {};

  bool contains(String id) {
    _dropExpired();
    return _expiryById.containsKey(id);
  }

  /// Marks every id used. Returns false, and marks nothing, when any of them
  /// was used before.
  bool addAll(Iterable<String> ids) {
    _dropExpired();
    final added = ids.toSet();
    if (added.any(_expiryById.containsKey)) return false;
    final expiresAt = _clock().add(lifetime).millisecondsSinceEpoch;
    for (final id in added) {
      _expiryById[id] = expiresAt;
    }
    while (_expiryById.length > maxEntries) {
      _expiryById.remove(_expiryById.keys.first);
    }
    return true;
  }

  Map<String, int> toJson() => Map<String, int>.of(_expiryById);

  void _dropExpired() {
    final now = _clock().millisecondsSinceEpoch;
    _expiryById.removeWhere((_, expiresAt) => expiresAt <= now);
  }
}

/// Largest single file a nearby request may declare (16 TiB). It only rules
/// out sizes no disk can hold, which would overflow totals and frame counts.
const int maxNearbyFileBytes = 17592186044416;

/// Longest transfer id accepted from a peer; the server caps ids alike.
const int maxNearbyTransferIdLength = 256;

/// Whether the declared files can be trusted for totals and bookkeeping:
/// at least one, each with its own id and a size a file can have.
bool areNearbyOfferFilesValid(Iterable<({String id, int size})> files) {
  final ids = <String>{};
  var total = 0;
  for (final file in files) {
    if (file.id.isEmpty ||
        file.id.length > maxNearbyTransferIdLength ||
        file.size < 0 ||
        file.size > maxNearbyFileBytes ||
        !ids.add(file.id)) {
      return false;
    }
    total += file.size;
    if (total > maxNearbyFileBytes) return false;
  }
  return ids.isNotEmpty;
}
