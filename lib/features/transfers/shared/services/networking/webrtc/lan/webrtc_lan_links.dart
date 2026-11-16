import 'dart:async';
import 'dart:typed_data';

import '../models/webrtc_chunk_cipher.dart';
import 'webrtc_lan_frame_socket.dart';

/// Unacknowledged chunks the sender keeps so a dropped socket can be replayed
/// over the data channel. At the LAN chunk size this bounds retention near 8 MB.
const int webRtcLanMaxWindow = 32;

/// How long the sender waits for a receiver ack before declaring the socket
/// stalled, and for the receiver to report its position after a drop.
const Duration webRtcLanAckTimeout = Duration(seconds: 10);
const Duration webRtcLanFallbackTimeout = Duration(seconds: 5);

/// One plaintext chunk held until the receiver confirms it.
class WebRTCLanRetainedChunk {
  WebRTCLanRetainedChunk({
    required this.index,
    required this.plain,
    this.recyclable,
  });

  final int index;
  final Uint8List plain;
  final Uint8List? recyclable;
}

/// Sender-side state of an upgraded transfer: the socket, its cipher, and the
/// window of chunks the receiver has not yet acknowledged.
class WebRTCLanSendLink {
  WebRTCLanSendLink({
    required this.socket,
    required this.cipher,
    required this.transferId,
    this.onRelease,
  }) {
    socket.done.then((_) => fail());
  }

  final WebRTCLanFrameSocket socket;
  final WebRTCChunkCipher cipher;
  final String transferId;
  void Function(Uint8List buffer)? onRelease;

  final List<WebRTCLanRetainedChunk> window = <WebRTCLanRetainedChunk>[];
  int ackedNext = 0;
  bool failed = false;
  bool fellBack = false;
  Completer<void> _signal = Completer<void>();
  final Completer<int> _fallbackNext = Completer<int>();

  void _wake() {
    final old = _signal;
    _signal = Completer<void>();
    if (!old.isCompleted) old.complete();
  }

  /// Marks the socket unusable. The caller then switches to the channel.
  void fail() {
    if (failed) return;
    failed = true;
    socket.close();
    _wake();
  }

  /// Receiver confirmed every frame below [next].
  void onAck(int next) {
    if (next <= ackedNext) return;
    ackedNext = next;
    window.removeWhere((chunk) {
      final done = chunk.index < next;
      if (done && chunk.recyclable != null) onRelease?.call(chunk.recyclable!);
      return done;
    });
    _wake();
  }

  /// Receiver reports its socket ended with [next] as the first missing frame.
  void onFallback(int next) {
    if (!_fallbackNext.isCompleted) _fallbackNext.complete(next);
    fail();
  }

  /// Retains [chunk] and writes [frame]. Returns false once the socket has
  /// failed; the chunk is then still in [window] for replay.
  Future<bool> send(WebRTCLanRetainedChunk chunk, Uint8List frame) async {
    window.add(chunk);
    if (failed) return false;
    try {
      await socket.sendFrame(frame);
    } catch (_) {
      fail();
      return false;
    }
    while (window.length >= webRtcLanMaxWindow && !failed) {
      await _waitSignal();
    }
    return !failed;
  }

  /// Waits until the receiver has confirmed [total] frames. False on failure.
  Future<bool> waitAcked(int total) async {
    while (ackedNext < total && !failed) {
      await _waitSignal();
    }
    return !failed && ackedNext >= total;
  }

  Future<void> _waitSignal() async {
    try {
      await _signal.future.timeout(webRtcLanAckTimeout);
    } on TimeoutException {
      fail();
    }
  }

  /// The receiver's first missing frame after a drop. Throws on timeout.
  Future<int> awaitFallbackNext() =>
      _fallbackNext.future.timeout(webRtcLanFallbackTimeout);

  /// Chunks the receiver is missing, oldest first, once [next] is known.
  List<WebRTCLanRetainedChunk> unackedFrom(int next) =>
      window.where((chunk) => chunk.index >= next).toList();

  void close() {
    fellBack = true;
    failed = true;
    socket.close();
    cipher.dispose();
    _wake();
  }
}

/// Receiver-side state of an upgraded transfer.
class WebRTCLanRecvLink {
  WebRTCLanRecvLink({
    required this.socket,
    required this.cipher,
    required this.transferId,
  });

  final WebRTCLanFrameSocket socket;
  final WebRTCChunkCipher cipher;
  final String transferId;

  /// Frames the sender asked to be confirmed with `lan_flush`, or -1.
  int flushTarget = -1;
  int lastAcked = 0;

  /// Set once the sender's flush was confirmed: the socket then closes
  /// normally and is not a drop.
  bool finished = false;

  void close() {
    finished = true;
    socket.close();
    cipher.dispose();
  }
}
