part of 'nearby_native_transport_service.dart';

/// Most bytes and payloads one endpoint may have here, all together, before a
/// `file_meta` says what they are.
const _maxUnannouncedBytes = 128 * 1024 * 1024;
const _maxUnannouncedPayloads = 16;

/// Most bytes one endpoint may have here for files the user has not accepted
/// yet. Versions up to 1.0.95 send a file before asking, so this is generous.
const _maxUnacceptedBytes = 2 * 1024 * 1024 * 1024;

/// Turns away or lets go of incoming payloads. Nearby writes a payload to
/// storage as it arrives, so each path also deletes what is already there.
extension NearbyNativeTransportServiceIncomingDrop
    on NearbyNativeTransportService {
  /// A payload arrived before the message that names it: normal for a moment,
  /// but not for long and not without limit.
  void _holdUnannounced(int payloadId, _IncomingNearbyFile file) {
    final unannounced = _incomingFiles.entries.where((entry) =>
        entry.value.endpointId == file.endpointId &&
        !_incomingMetas.containsKey(entry.key) &&
        !_offers.refused.containsKey(entry.key));
    if (unannounced.length > _maxUnannouncedPayloads) {
      unawaited(_dropPayload(payloadId, file.endpointId));
      return;
    }
    file.metaTimer = Timer(_timings.fileMeta, () {
      if (!_incomingMetas.containsKey(payloadId)) {
        unawaited(_dropPayload(payloadId, file.endpointId));
      }
    });
  }

  /// The bytes [endpointId] has stored here in payloads whose announcement, or
  /// lack of one, fits [test].
  int _heldBytes(
          String endpointId, bool Function(_IncomingNearbyMeta? meta) test) =>
      _incomingFiles.entries
          .where((entry) =>
              entry.value.endpointId == endpointId &&
              !_offers.refused.containsKey(entry.key) &&
              test(_incomingMetas[entry.key]))
          .fold(0, (sum, entry) => sum + entry.value.bytes);

  /// Cancels a payload that is still arriving, or deletes a finished one.
  Future<void> _dropPayload(int payloadId, String endpointId) async {
    final file = _incomingFiles[payloadId];
    file?.metaTimer?.cancel();
    if (file != null && file.completed) {
      _incomingFiles.remove(payloadId);
      await _discardIncomingUri(file.uri);
      return;
    }
    // Deleted once Nearby reports the end, or when the link closes.
    _rememberRefused(payloadId, endpointId);
    try {
      await _nearby.cancelPayload(payloadId);
    } catch (error) {
      Zap.log('NearbyNativeTransport: cancelPayload failed: $error');
    }
  }

  /// Nearby never reports the end of a payload that does not exist, so ids
  /// without one are kept only up to a limit, oldest out first.
  void _rememberRefused(int payloadId, String endpointId) {
    _offers.refused[payloadId] = endpointId;
    final withoutFile = [
      for (final entry in _offers.refused.entries)
        if (entry.value == endpointId && !_incomingFiles.containsKey(entry.key))
          entry.key,
    ];
    if (withoutFile.length > _IncomingNearbyOffer.maxFiles) {
      _offers.refused.remove(withoutFile.first);
    }
  }

  void _noteFileActivity(String endpointId) {
    (_radio.fileClocks[endpointId] ??= Stopwatch())
      ..start()
      ..reset();
  }

  /// Gives up on an announced file that never comes. Files are sent one after
  /// another, so the wait counts from the last sign of any file.
  void _awaitPayload(_IncomingNearbyMeta meta, [Duration? wait]) {
    final limit = _timings.payloadStart;
    meta.fileTimer = Timer(wait ?? limit, () {
      if (!_isCurrent(meta) || _incomingFiles.containsKey(meta.payloadId)) {
        return;
      }
      final idle = _radio.fileClocks[meta.endpointId]?.elapsed;
      if (idle != null && idle < limit) {
        _awaitPayload(meta, limit - idle);
        return;
      }
      unawaited(_refuseMidway(meta, 'The sender never sent the file.'));
    });
  }

  /// Tells the sender no and keeps nothing of [meta].
  Future<void> _refuseIncoming(_IncomingNearbyMeta meta,
      {String? detail}) async {
    _forgetMeta(meta.payloadId);
    await _sendResult(
      meta.endpointId,
      meta.payloadId,
      status: 'failed',
      detail: detail ?? AppCopy.text('ui48eddaf4'),
    );
    await _dropPayload(meta.payloadId, meta.endpointId);
  }

  /// Turns [meta] away for what its sender does, even if the user accepted it.
  Future<void> _refuseMidway(_IncomingNearbyMeta meta, String detail) async {
    await _refuseIncoming(meta, detail: detail);
    if (meta.accepted != null) await _failIncoming(meta, detail);
  }

  void _forgetMeta(int payloadId) {
    _incomingMetas.remove(payloadId)?.fileTimer?.cancel();
    _releaseDigestWait(payloadId);
    _closePromptFor(payloadId);
  }

  void _closePromptFor(int payloadId) {
    for (final prompt in _offers.openPrompts.values.toList()) {
      if (prompt.payloadIds.remove(payloadId) && prompt.payloadIds.isEmpty) {
        prompt.watch.markGone();
      }
    }
  }

  /// Drops everything held for an incoming payload that will never finish.
  Future<void> _abandonIncoming(int payloadId, String detail) async {
    final meta = _incomingMetas[payloadId];
    final file = _incomingFiles.remove(payloadId);
    file?.metaTimer?.cancel();
    _offers.refused.remove(payloadId);
    _forgetMeta(payloadId);
    if (file != null) await _discardIncomingUri(file.uri);
    if (meta != null && meta.accepted != null) {
      await _failIncoming(meta, detail);
    }
  }

  /// The link with [endpointId] closed. A fully received file may still be
  /// waiting for the user to accept it, so only that stays.
  void _dropIncomingFrom(String endpointId) {
    final payloadIds = {
      for (final entry in _incomingFiles.entries)
        if (entry.value.endpointId == endpointId) entry.key,
      for (final meta in _incomingMetas.values)
        if (meta.endpointId == endpointId) meta.payloadId,
    };
    for (final payloadId in payloadIds) {
      final received = _incomingMetas.containsKey(payloadId) &&
          (_incomingFiles[payloadId]?.completed ?? false);
      if (received) continue;
      unawaited(_abandonIncoming(
          payloadId, 'The connection to the other device was lost.'));
    }
    _offers.refused.removeWhere((_, endpoint) => endpoint == endpointId);
    _radio.fileClocks.remove(endpointId);
  }

  /// Sign-out or shutdown: nothing half-received or unanswered stays behind.
  void _dropAllIncoming() {
    for (final timer in _offers.promptTimers.values) {
      timer.cancel();
    }
    _offers.promptTimers.clear();
    _offers.unprompted.clear();
    final accepted = {
      for (final meta in _incomingMetas.values)
        if (meta.accepted != null) meta.transferId,
    };
    _incomingMetas.keys.toList().forEach(_forgetMeta);
    TransportTransferSupport.releaseTransfers(
        activeTransfers.where((item) => accepted.contains(item.id)));
    for (final payloadId in _incomingFiles.keys.toList()) {
      final file = _incomingFiles.remove(payloadId)!;
      file.metaTimer?.cancel();
      // A save in progress notices its missing meta and cleans up itself.
      if (_finalizingPayloads.contains(payloadId)) continue;
      unawaited(_discardIncomingUri(file.uri));
    }
    _offers.refused.clear();
    _radio.fileClocks.clear();
  }
}
