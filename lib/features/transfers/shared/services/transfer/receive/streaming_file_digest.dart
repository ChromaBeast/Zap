import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:zap/shared/native/native_crypto_kill_switch.dart';
import 'package:zap/shared/native/native_sha256.dart';

/// A running SHA-256 on a worker isolate, fed one chunk at a time while a file
/// is being sent or received, so no separate pass over the file is needed and
/// the hashing never runs on the UI isolate.
///
/// Unlike the WebRTC incoming digest, which gives up when it falls behind,
/// [add] applies backpressure: it completes only once the worker's backlog is
/// below [maxOutstandingBytes]. Callers that await it are therefore paced by
/// the hash instead of queueing the file in memory, and [finish] always yields
/// a digest.
///
/// Small files never pay for an isolate: bytes are held until more than
/// [inlineLimitBytes] have arrived, and a file that ends below that is hashed
/// in place, which is cheaper than spawning a worker.
///
/// When the Rust library is bundled (and [nativeCryptoAllowed]), every chunk is
/// hashed inline on the calling isolate instead: native SHA-256 outpaces the
/// link, so there is no worker, no port copy and no backpressure wait.
class StreamingFileDigest {
  StreamingFileDigest({
    this.maxOutstandingBytes = 8 * 1024 * 1024,
    this.inlineLimitBytes = 1024 * 1024,
    bool? allowNative,
    String? nativeLibraryPath,
  }) : _native = (allowNative ?? nativeCryptoAllowed())
            ? NativeSha256.tryCreate(libraryPath: nativeLibraryPath)
            : null {
    _result.future.ignore();
  }

  final int maxOutstandingBytes;
  final int inlineLimitBytes;
  final NativeSha256? _native;

  /// Whether this digest hashes with the Rust library.
  bool get usesNative => _native != null;

  final List<Uint8List> _held = [];
  int _heldBytes = 0;
  Future<SendPort>? _commandPortFuture;

  Future<SendPort> get _commandPort {
    final existing = _commandPortFuture;
    if (existing != null) return existing;
    final started = _start();
    // Observed by add()/finish(); must not surface as an unhandled error if
    // the digest is disposed before either runs.
    started.ignore();
    return _commandPortFuture = started;
  }

  final ReceivePort _replyPort = ReceivePort();
  final Completer<String> _result = Completer<String>();
  Completer<void>? _drained;
  Isolate? _isolate;
  int _outstandingBytes = 0;
  bool _finished = false;
  bool _disposed = false;

  Future<SendPort> _start() async {
    final handshake = Completer<SendPort>();
    _replyPort.listen((Object? message) {
      if (message is SendPort) {
        handshake.complete(message);
      } else if (message is int) {
        // Acknowledgement of that many absorbed bytes.
        _outstandingBytes -= message;
        if (_outstandingBytes <= maxOutstandingBytes ~/ 2) _wake();
      } else if (!_result.isCompleted) {
        if (message is String) {
          _result.complete(message);
        } else {
          _result.completeError(StateError('Digest worker failed.'));
        }
      }
    });
    final isolate = await Isolate.spawn(
      _streamingDigestWorker,
      _replyPort.sendPort,
      debugName: 'streaming-file-digest',
    );
    if (_disposed) {
      isolate.kill(priority: Isolate.immediate);
      throw StateError('Digest disposed.');
    }
    _isolate = isolate;
    return handshake.future;
  }

  /// Appends [chunk] in file order. The chunk must not be modified afterwards.
  Future<void> add(Uint8List chunk) async {
    if (_finished || _disposed) throw StateError('Digest is closed.');
    final native = _native;
    if (native != null) {
      native.add(chunk);
      return;
    }
    if (_commandPortFuture == null) {
      _held.add(chunk);
      _heldBytes += chunk.length;
      if (_heldBytes <= inlineLimitBytes) return;
      // Large after all: hand everything held so far to a worker.
      final port = await _commandPort;
      for (final held in _held) {
        _outstandingBytes += held.length;
        port.send(held);
      }
      _held.clear();
      await _waitForBacklog();
      return;
    }
    final port = await _commandPort;
    _outstandingBytes += chunk.length;
    port.send(chunk);
    await _waitForBacklog();
  }

  Future<void> _waitForBacklog() async {
    while (_outstandingBytes > maxOutstandingBytes && !_disposed) {
      await (_drained ??= Completer<void>()).future;
    }
  }

  /// Hex digest of everything added. Releases the worker.
  Future<String> finish() async {
    if (_disposed) throw StateError('Digest is closed.');
    final native = _native;
    if (native != null) {
      _finished = true;
      try {
        return native.close().toString();
      } finally {
        dispose();
      }
    }
    if (_commandPortFuture == null) {
      _finished = true;
      final sink = _DigestSink();
      final input = sha256.startChunkedConversion(sink);
      for (final held in _held) {
        input.add(held);
      }
      input.close();
      dispose();
      return sink.value.toString();
    }
    if (!_finished) {
      _finished = true;
      (await _commandPort).send(null);
    }
    try {
      return await _result.future;
    } finally {
      dispose();
    }
  }

  /// Abandons the digest and releases the worker. Safe to call twice.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    if (!_result.isCompleted) {
      _result.completeError(StateError('Digest disposed.'));
    }
    _wake();
    _held.clear();
    _native?.dispose();
    _replyPort.close();
    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;
  }

  void _wake() {
    final drained = _drained;
    _drained = null;
    if (drained != null && !drained.isCompleted) drained.complete();
  }
}

/// Every message is a chunk to absorb, acknowledged with its length; null
/// means "close and reply with the digest".
void _streamingDigestWorker(SendPort replyPort) {
  final digestSink = _DigestSink();
  final input = sha256.startChunkedConversion(digestSink);
  final commands = ReceivePort();
  commands.listen((Object? message) {
    if (message == null) {
      input.close();
      replyPort.send(digestSink.value?.toString());
      commands.close();
      return;
    }
    final chunk = message as Uint8List;
    input.add(chunk);
    replyPort.send(chunk.length);
  });
  replyPort.send(commands.sendPort);
}

class _DigestSink implements Sink<Digest> {
  Digest? value;

  @override
  void add(Digest data) => value = data;

  @override
  void close() {}
}
