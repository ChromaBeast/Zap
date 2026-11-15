part of '../webrtc_manager.dart';

/// Byte accounting and progress reporting for one outgoing transfer.
///
/// Counts are in file coordinates: [offset] plus what has been sent since. With
/// streamed compression the channel only sees compressed bytes, so those are
/// mapped back through the compression ratio observed so far.
class _OutgoingProgress {
  _OutgoingProgress(
    this._manager, {
    required this.channel,
    required this.size,
    required this.offset,
    required this.transferId,
    required this.progressId,
    this.compressed = false,
  }) : _lastLogged = offset;

  // The rule used to be every 10 MB, which fired ten times a second on a fast
  // LAN link; _logTransferState is not cheap (payload build, sanitize pass,
  // Crashlytics breadcrumb, telemetry record), so the interval is time-bound.
  static const _logIntervalMs = 2000;
  static const _notifyIntervalMs = 100;

  final WebRTCManager _manager;
  final RTCDataChannel channel;
  final int size;
  final int offset;
  final String? transferId;
  final String? progressId;
  final bool compressed;

  /// Original file bytes read from the source since [offset].
  int sourceRead = 0;

  /// Payload bytes pulled from the (possibly compressed) stream, and handed to
  /// the channel, since [offset] — both before encryption.
  int wirePulled = 0;
  int wireSent = 0;

  int _lastLogged;
  int _lastLogMs = 0;
  int _lastNotifyMs = 0;

  int get sent => _fileBytes(wireSent);

  int _fileBytes(int wire) {
    if (!compressed) return offset + wire;
    if (wirePulled <= 0 || wire <= 0) return offset;
    if (wire >= wirePulled) return offset + sourceRead;
    return offset + (sourceRead * wire / wirePulled).floor();
  }

  /// `sent` counts bytes handed to channel.send, and the SCTP send buffer can
  /// hold megabytes of those before the peer sees any — reporting it directly
  /// drives the sender's UI to 100% while the receiver is still writing.
  /// Netting out bufferedAmount tracks bytes actually on the wire. It counts
  /// encrypted frames (20 bytes of length + MAC per chunk), so this
  /// under-reports by ~0.008% of a 256 KB chunk while frames are queued; the
  /// clamp absorbs that and the drain-loop flush delivers the exact 1.0.
  void notify({required bool force}) {
    final id = progressId;
    if (size <= 0 || id == null) return;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    if (!force && nowMs - _lastNotifyMs < _notifyIntervalMs) return;
    _lastNotifyMs = nowMs;
    final onWire = _fileBytes(wireSent - (channel.bufferedAmount ?? 0));
    final progress = (onWire / size).clamp(0.0, 1.0);
    for (final listener in List.of(_manager._progressListeners)) {
      listener(id, progress);
    }
  }

  void logIfDue(Map<String, dynamic> extra) {
    if (!_shouldLog()) return;
    _manager._logTransferState('send_progress', transferId: transferId, data: {
      'sentBytes': sent,
      'fileSize': size,
      'bufferedAmount': channel.bufferedAmount,
      ...extra,
    });
    _lastLogged = sent;
  }

  bool _shouldLog() {
    if (sent == size) return true;
    if (size <= 0) return false;
    final current = sent / size;
    final previous = _lastLogged / size;
    final crossedQuartile = (current >= 0.25 && previous < 0.25) ||
        (current >= 0.50 && previous < 0.50) ||
        (current >= 0.75 && previous < 0.75);
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final due = crossedQuartile ||
        (sent > _lastLogged && nowMs - _lastLogMs >= _logIntervalMs);
    if (due) _lastLogMs = nowMs;
    return due;
  }
}
