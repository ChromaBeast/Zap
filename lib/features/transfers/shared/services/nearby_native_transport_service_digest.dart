part of 'nearby_native_transport_service.dart';

/// Capability exchange and deferred-checksum bookkeeping. Each side sends a
/// `hello` on connect; a sender defers the checksum only for a peer whose
/// hello listed [NearbyNativeProtocol.deferredHashCap].
class _NearbyDigestState {
  final Map<String, Set<String>> peerCaps = {};
  final Map<String, Completer<void>> helloWaiters = {};
  final Map<int, Completer<String?>> digests = {};

  /// Serialises background hashing so a batch reads one file at a time.
  Future<void> hashQueue = Future<void>.value();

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

  /// Waits briefly for the peer's hello; builds without it never send one.
  Future<bool> _peerTakesDeferredHash(String endpointId) async {
    if (!_digest.peerCaps.containsKey(endpointId)) {
      final waiter =
          _digest.helloWaiters.putIfAbsent(endpointId, Completer<void>.new);
      await waiter.future.timeout(_timings.hello, onTimeout: () {});
      _digest.helloWaiters.remove(endpointId);
      // A hello that arrives later still replaces this empty set.
      _digest.peerCaps.putIfAbsent(endpointId, () => <String>{});
    }
    return _digest.peerCaps[endpointId]!
        .contains(NearbyNativeProtocol.deferredHashCap);
  }

  /// Hashes [file] behind any earlier file of this batch, then sends the
  /// digest. A failed hash is still reported so the receiver fails fast.
  void _queueDigest(String endpointId, int payloadId, ShareableFile file) {
    final hashed = _digest.hashQueue.then((_) async {
      try {
        return await TransferChecksum.sha256ForShareableFile(file);
      } catch (error) {
        Zap.log('NearbyNativeTransport: hashing $payloadId failed: $error');
        return null;
      }
    });
    _digest.hashQueue = hashed.then((_) {});
    unawaited(hashed.then((sha256) async {
      try {
        await _sendControl(
          endpointId,
          NearbyNativeProtocol.digestMessage(payloadId, sha256),
        );
      } catch (error) {
        Zap.log('NearbyNativeTransport: digest for $payloadId failed: $error');
      }
    }));
  }

  void _onFileDigest(String endpointId, NearbyNativePayloadMessage message) {
    final payloadId = message.payloadId;
    if (payloadId == null) return;
    final meta = _incomingMetas[payloadId];
    if (meta != null && meta.endpointId != endpointId) return;
    final waiter = _digest.digestFor(payloadId);
    if (!waiter.isCompleted) waiter.complete(message.sha256);
  }

  /// The checksum the saved file must match, or null for a legacy sender
  /// that sent none. Throws when a deferred digest is missing or empty.
  Future<String?> _expectedDigest(_IncomingNearbyMeta meta) async {
    if (!meta.deferredHash) return meta.sha256;
    final digest = await _digest
        .digestFor(meta.payloadId)
        .future
        .timeout(_timings.digestTimeout(meta.size), onTimeout: () {
      throw StateError('The sender never confirmed the file checksum.');
    });
    if (digest == null || digest.isEmpty) {
      throw StateError('The sender could not checksum the file.');
    }
    return digest;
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
