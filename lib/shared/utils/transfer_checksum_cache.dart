import 'dart:collection';

/// Small process-local cache. Callers include file metadata in the key and
/// verify it again after hashing before a result can be retained.
class TransferChecksumCache {
  TransferChecksumCache({this.capacity = 32});

  final int capacity;
  final LinkedHashMap<String, Future<String?>> _entries = LinkedHashMap();

  Future<String?> getOrCompute(
    String key,
    Future<String?> Function() compute,
  ) {
    final existing = _entries.remove(key);
    if (existing != null) {
      _entries[key] = existing;
      return existing;
    }

    final future = Future<String?>.sync(compute);
    _entries[key] = future;
    while (_entries.length > capacity) {
      _entries.remove(_entries.keys.first);
    }
    future.then((value) {
      if (value == null && identical(_entries[key], future)) {
        _entries.remove(key);
      }
    }, onError: (Object _) {
      if (identical(_entries[key], future)) _entries.remove(key);
    });
    return future;
  }
}
