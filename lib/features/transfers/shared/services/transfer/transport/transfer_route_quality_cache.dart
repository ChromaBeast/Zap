import 'dart:async';
import 'package:get_storage/get_storage.dart';

class TransferRouteQualityEntry {
  const TransferRouteQualityEntry({
    required this.transportId,
    required this.targetKey,
    required this.successCount,
    required this.failureCount,
    required this.recordedAt,
    this.lastEventWasSuccess = false,
  });

  final String transportId;
  final String targetKey;
  final int successCount;
  final int failureCount;
  final DateTime recordedAt;
  final bool lastEventWasSuccess;

  Map<String, dynamic> toJson() {
    return {
      'transportId': transportId,
      'targetKey': targetKey,
      'successCount': successCount,
      'failureCount': failureCount,
      'recordedAtMs': recordedAt.millisecondsSinceEpoch,
      'lastEventWasSuccess': lastEventWasSuccess,
    };
  }

  factory TransferRouteQualityEntry.fromJson(Map<dynamic, dynamic> json) {
    return TransferRouteQualityEntry(
      transportId: json['transportId'] as String? ?? 'unknown',
      targetKey: json['targetKey'] as String? ?? 'unknown',
      successCount: (json['successCount'] as num?)?.toInt() ?? 0,
      failureCount: (json['failureCount'] as num?)?.toInt() ?? 0,
      recordedAt: DateTime.fromMillisecondsSinceEpoch(
        (json['recordedAtMs'] as num?)?.toInt() ?? 0,
      ),
      lastEventWasSuccess: json['lastEventWasSuccess'] as bool? ?? false,
    );
  }

  TransferRouteQualityEntry recordSuccess({DateTime? now}) {
    return TransferRouteQualityEntry(
      transportId: transportId,
      targetKey: targetKey,
      successCount: successCount + 1,
      failureCount: failureCount,
      recordedAt: now ?? DateTime.now(),
      lastEventWasSuccess: true,
    );
  }

  TransferRouteQualityEntry recordFailure({DateTime? now}) {
    return TransferRouteQualityEntry(
      transportId: transportId,
      targetKey: targetKey,
      successCount: successCount,
      failureCount: failureCount + 1,
      recordedAt: now ?? DateTime.now(),
      lastEventWasSuccess: false,
    );
  }
}

class TransferRouteQualityCache {
  TransferRouteQualityCache({
    this.ttl = const Duration(minutes: 10),
    GetStorage? storage,
  }) : _storage = storage {
    // Hydrate eagerly so the first send tap doesn't synchronously parse
    // the JSON history list on the UI thread.
    _hydrateIfNeeded();
  }

  static const _storageKey = 'transfer.routeQuality.v1';

  final Duration ttl;
  final GetStorage? _storage;
  final Map<String, TransferRouteQualityEntry> _entries = {};
  bool _hydrated = false;
  Timer? _persistTimer;

  void _persistDebounced() {
    _persistTimer?.cancel();
    _persistTimer = Timer(const Duration(seconds: 2), () {
      _persist();
    });
  }

  double scoreAdjustment({
    required String targetKey,
    required String transportId,
    DateTime? now,
  }) {
    _hydrateIfNeeded();
    final entry = _entryFor(targetKey, transportId, now: now);
    if (entry == null) return 0;
    var score = (entry.successCount * 10.0) - (entry.failureCount * 12.0);
    if (entry.lastEventWasSuccess && entry.successCount > entry.failureCount) {
      score += 8.0;
    }
    if (score < -50.0) {
      score = -50.0;
    }
    return score;
  }

  void recordSuccess({
    required String targetKey,
    required String transportId,
    DateTime? now,
  }) {
    _hydrateIfNeeded();
    final key = _key(targetKey, transportId);
    final current = _entries[key] ??
        TransferRouteQualityEntry(
          targetKey: targetKey,
          transportId: transportId,
          successCount: 0,
          failureCount: 0,
          recordedAt: now ?? DateTime.now(),
        );
    _entries[key] = current.recordSuccess(now: now);
    _persistDebounced();
  }

  void recordFailure({
    required String targetKey,
    required String transportId,
    DateTime? now,
  }) {
    _hydrateIfNeeded();
    final key = _key(targetKey, transportId);
    final current = _entries[key] ??
        TransferRouteQualityEntry(
          targetKey: targetKey,
          transportId: transportId,
          successCount: 0,
          failureCount: 0,
          recordedAt: now ?? DateTime.now(),
        );
    _entries[key] = current.recordFailure(now: now);
    _persistDebounced();
  }

  List<TransferRouteQualityEntry> activeEntries({DateTime? now}) {
    _hydrateIfNeeded();
    _pruneExpired(now: now);
    final values = _entries.values.toList(growable: false)
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
    return values;
  }

  TransferRouteQualityEntry? _entryFor(
    String targetKey,
    String transportId, {
    DateTime? now,
  }) {
    final entry = _entries[_key(targetKey, transportId)];
    if (entry == null) return null;
    final reference = now ?? DateTime.now();
    if (reference.isAfter(entry.recordedAt.add(ttl))) {
      _entries.remove(_key(targetKey, transportId));
      _persistDebounced();
      return null;
    }
    return entry;
  }

  void _hydrateIfNeeded() {
    if (_hydrated) return;
    _hydrated = true;
    final storage = _storage;
    if (storage == null) return;
    final raw = storage.read<List<dynamic>>(_storageKey);
    if (raw == null || raw.isEmpty) return;
    for (final item in raw) {
      if (item is! Map<dynamic, dynamic>) continue;
      final entry = TransferRouteQualityEntry.fromJson(item);
      _entries[_key(entry.targetKey, entry.transportId)] = entry;
    }
    _pruneExpired();
  }

  void _pruneExpired({DateTime? now}) {
    if (_entries.isEmpty) return;
    final reference = now ?? DateTime.now();
    final keysToRemove = <String>[];
    for (final mapEntry in _entries.entries) {
      if (reference.isAfter(mapEntry.value.recordedAt.add(ttl))) {
        keysToRemove.add(mapEntry.key);
      }
    }
    if (keysToRemove.isEmpty) return;
    for (final key in keysToRemove) {
      _entries.remove(key);
    }
    _persistDebounced();
  }

  void _persist() {
    final storage = _storage;
    if (storage == null) return;
    final payload =
        _entries.values.map((entry) => entry.toJson()).toList(growable: false);
    storage.write(_storageKey, payload);
  }

  String _key(String targetKey, String transportId) {
    return '$targetKey::$transportId';
  }
}
