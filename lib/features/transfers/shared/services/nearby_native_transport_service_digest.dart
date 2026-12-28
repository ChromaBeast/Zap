part of 'nearby_native_transport_service.dart';

/// Capability exchange and deferred-checksum bookkeeping. Each side sends a
/// `hello` on connect; a sender defers the checksum only for a peer whose
/// hello listed [NearbyNativeProtocol.deferredHashCap].
class _NearbyDigestState {
  final Map<String, Set<String>> peerCaps = {};
  final Map<String, Completer<void>> helloWaiters = {};
  final Map<int, Completer<String?>> digests = {};

  Completer<String?> digestFor(int payloadId) =>
      digests.putIfAbsent(payloadId, Completer<String?>.new);
}

extension NearbyNativeTransportServiceDigest on NearbyNativeTransportService {
  Future<void> _sendControl(String endpointId, Map<String, dynamic> body) =>
      _nearby.sendBytesPayload(endpointId, utf8.encode(jsonEncode(body)));

  Future<void> _sendHello(String endpointId) async {
    try {
      await _sendControl(endpointId, NearbyNativeProtocol.helloMessage());
    } catch (error) {
      Zap.log('NearbyNativeTransport: hello to $endpointId failed: $error');
    }
  }

  void _onHello(String endpointId, NearbyNativePayloadMessage message) {
    _digest.peerCaps[endpointId] = message.caps.toSet();
    final waiter = _digest.helloWaiters.remove(endpointId);
    if (waiter != null && !waiter.isCompleted) waiter.complete();
  }

  /// What the peer's hello lists. Waits briefly for it; builds without it
  /// never send one and list nothing.
  Future<Set<String>> _peerCapabilities(String endpointId) async {
    if (!_digest.peerCaps.containsKey(endpointId)) {
      final waiter =
          _digest.helloWaiters.putIfAbsent(endpointId, Completer<void>.new);
      await waiter.future.timeout(_timings.hello, onTimeout: () {});
      _digest.helloWaiters.remove(endpointId);
      // A hello that arrives later still replaces this empty set.
      _digest.peerCaps.putIfAbsent(endpointId, () => <String>{});
    }
    return _digest.peerCaps[endpointId] ?? const <String>{};
  }

  /// Hashes [file] alongside its payload, then sends the digest. Hashes are
  /// not queued behind each other: the receiver's deadline only allows for
  /// this file's own size. A failed hash is still reported so the receiver
  /// fails fast.
  void _queueDigest(String endpointId, int payloadId, ShareableFile file) {
    unawaited(() async {
      String? sha256;
      try {
        sha256 = await TransferChecksum.sha256ForShareableFile(file);
      } catch (error) {
        Zap.log('NearbyNativeTransport: hashing $payloadId failed: $error');
      }
      try {
        await _sendControl(
          endpointId,
          NearbyNativeProtocol.digestMessage(payloadId, sha256),
        );
      } catch (error) {
        Zap.log('NearbyNativeTransport: digest for $payloadId failed: $error');
      }
    }());
  }

  void _onFileDigest(String endpointId, NearbyNativePayloadMessage message) {
    final payloadId = message.payloadId;
    if (payloadId == null) return;
    // The sender sends file_meta before file_digest, so a digest without a
    // matching incoming payload is stale or bogus; holding it would leak.
    final meta = _incomingMetas[payloadId];
    if (meta == null || meta.endpointId != endpointId) return;
    final waiter = _digest.digestFor(payloadId);
    if (!waiter.isCompleted) waiter.complete(message.sha256);
  }

  /// The checksum the saved file must match, or null for a legacy sender
  /// that sent none. Throws when a deferred digest is missing or empty, and
  /// [_ReceiveCancelled] when the transfer was cancelled meanwhile.
  Future<String?> _expectedDigest(_IncomingNearbyMeta meta) async {
    _throwIfCancelled(meta);
    if (!meta.deferredHash) return meta.sha256;
    final digest = await _digest
        .digestFor(meta.payloadId)
        .future
        .timeout(_timings.digestTimeout(meta.size), onTimeout: () {
      throw StateError('The sender never confirmed the file checksum.');
    });
    _throwIfCancelled(meta);
    if (digest == null || digest.isEmpty) {
      throw StateError('The sender could not checksum the file.');
    }
    return digest;
  }

  /// Cancelling an incoming transfer drops its meta; a finalize still running
  /// for it must not save or report the file.
  void _throwIfCancelled(_IncomingNearbyMeta meta) {
    if (!identical(_incomingMetas[meta.payloadId], meta)) {
      throw const _ReceiveCancelled();
    }
  }

  /// Releases a finalize waiting on [payloadId]'s digest after a cancel.
  void _releaseDigestWait(int payloadId) {
    final waiter = _digest.digests.remove(payloadId);
    if (waiter != null && !waiter.isCompleted) waiter.complete(null);
  }

  /// Unblocks deferred waits for [endpointId] and drops its capabilities.
  void _forgetEndpointDigests(String endpointId) {
    _digest.peerCaps.remove(endpointId);
    for (final meta in _incomingMetas.values) {
      if (meta.endpointId != endpointId || !meta.deferredHash) continue;
      final waiter = _digest.digestFor(meta.payloadId);
      if (!waiter.isCompleted) waiter.complete(null);
    }
    _digest.digests.removeWhere((payloadId, waiter) =>
        waiter.isCompleted && !_incomingMetas.containsKey(payloadId));
  }
}

class _ReceiveCancelled implements Exception {
  const _ReceiveCancelled();
  @override
  String toString() => 'The transfer was cancelled on this device.';
}
