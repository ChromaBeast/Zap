/// Admission control for `POST /nearby/request`.
///
/// Any device on the LAN can reach the server, so an unauthenticated peer must
/// not be able to stack unlimited prompts or burn CPU on key agreement.
/// Pure and clock-injectable so it can be tested without sockets.
class OfflineNearbyRequestLimiter {
  OfflineNearbyRequestLimiter({
    this.maxPending = defaultMaxPending,
    this.maxPendingPerSource = defaultMaxPendingPerSource,
    this.perSourcePerWindow = defaultPerSourcePerWindow,
    this.globalPerWindow = defaultGlobalPerWindow,
    this.window = const Duration(minutes: 1),
    this.maxTrackedSources = 256,
  });

  static const defaultMaxPending = 3;

  /// Below [defaultMaxPending], so one host never holds every slot.
  static const defaultMaxPendingPerSource = 2;
  static const defaultPerSourcePerWindow = 10;
  static const defaultGlobalPerWindow = 30;

  final int maxPending;
  final int maxPendingPerSource;
  final int perSourcePerWindow;
  final int globalPerWindow;
  final Duration window;
  final int maxTrackedSources;

  final Map<String, List<DateTime>> _bySource = {};
  final List<DateTime> _global = [];
  final Map<String, int> _pendingBySource = {};
  int _pending = 0;

  int get pending => _pending;

  /// Reserves a slot for a request from [source]. Returns false (and reserves
  /// nothing) when a limit is hit. Every true result must be paired with one
  /// [release] of the same source.
  bool tryAcquire(String source, {DateTime? now}) {
    final at = now ?? DateTime.now();
    final cutoff = at.subtract(window);
    _global.removeWhere((t) => !t.isAfter(cutoff));
    final hits = _bySource[source] ?? <DateTime>[];
    hits.removeWhere((t) => !t.isAfter(cutoff));
    final pendingHere = _pendingBySource[source] ?? 0;
    if (_pending >= maxPending ||
        pendingHere >= maxPendingPerSource ||
        _global.length >= globalPerWindow ||
        hits.length >= perSourcePerWindow) {
      if (hits.isEmpty) _bySource.remove(source);
      return false;
    }
    hits.add(at);
    _global.add(at);
    _bySource[source] = hits;
    _trimSources(cutoff);
    _pending += 1;
    _pendingBySource[source] = pendingHere + 1;
    return true;
  }

  void release(String source) {
    final pendingHere = _pendingBySource[source] ?? 0;
    if (pendingHere == 0) return;
    _pending -= 1;
    if (pendingHere == 1) {
      _pendingBySource.remove(source);
    } else {
      _pendingBySource[source] = pendingHere - 1;
    }
  }

  void reset() {
    _bySource.clear();
    _global.clear();
    _pendingBySource.clear();
    _pending = 0;
  }

  void _trimSources(DateTime cutoff) {
    if (_bySource.length <= maxTrackedSources) return;
    _bySource.removeWhere(
      (_, times) => times.isEmpty || !times.last.isAfter(cutoff),
    );
    while (_bySource.length > maxTrackedSources) {
      _bySource.remove(_bySource.keys.first);
    }
  }
}
