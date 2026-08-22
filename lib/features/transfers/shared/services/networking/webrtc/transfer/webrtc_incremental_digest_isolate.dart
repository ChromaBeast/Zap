import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../models/webrtc_incremental_digest.dart';

/// Runs the incoming transfer's SHA-256 on a worker isolate, fed one chunk at a
/// time as they arrive.
///
/// The alternative — and what this replaces — is hashing the saved file after
/// the transfer finishes: a second full read pass and a second full hash pass
/// over every byte, both of them after the user has been told the transfer is
/// done. Hashing on arrival overlaps that work with the transfer itself, at the
/// cost of one port copy per chunk.
///
/// The hash is inherently sequential, so this is a single isolate rather than a
/// pool, and it is only worth starting when the sender actually supplied a
/// checksum to compare against.
class WebRTCIsolateIncrementalDigest implements WebRTCIncrementalDigest {
  WebRTCIsolateIncrementalDigest({int maxOutstandingBytes = 16 * 1024 * 1024})
      : _maxOutstandingBytes = maxOutstandingBytes {
    _commandPort = _start();
    // A spawn failure must not surface as an unhandled async error; finish()
    // reports it by returning null so the caller re-reads the file.
    _commandPort.catchError((Object error, StackTrace stackTrace) {
      _failed = true;
      return Future<SendPort>.error(error, stackTrace);
    });
  }

  /// Sends are fire-and-forget so hashing overlaps the transfer, which means the
  /// worker's queue is the only thing absorbing the difference between arrival
  /// rate and hash rate. Unencrypted transfers on a fast link can arrive faster
  /// than pure-Dart SHA-256 consumes, so the window is bounded: once this much
  /// is unacknowledged the digest gives up and verification falls back to
  /// reading the file, which is slower but bounded in memory.
  final int _maxOutstandingBytes;

  late final Future<SendPort> _commandPort;
  final ReceivePort _replyPort = ReceivePort();
  final Completer<String?> _result = Completer<String?>();
  Isolate? _isolate;
  int _outstandingBytes = 0;
  bool _failed = false;
  bool _finished = false;
  bool _disposed = false;

  Future<SendPort> _start() async {
    final handshake = Completer<SendPort>();
    _replyPort.listen((Object? message) {
      if (message is SendPort) {
        if (!handshake.isCompleted) handshake.complete(message);
        return;
      }
      // An int is an acknowledgement of that many absorbed bytes; anything else
      // is the final digest (or null if the worker could not produce one).
      if (message is int) {
        _outstandingBytes -= message;
        return;
      }
      if (!_result.isCompleted) {
        _result.complete(message is String ? message : null);
      }
    });
    final isolate = await Isolate.spawn(
      _incrementalDigestWorkerEntry,
      _replyPort.sendPort,
      debugName: 'webrtc-incoming-digest',
    );
    if (_disposed) {
      isolate.kill(priority: Isolate.immediate);
    } else {
      _isolate = isolate;
    }
    return handshake.future;
  }

  @override
  void add(Uint8List chunk) {
    if (_failed || _finished || _disposed) return;
    if (_outstandingBytes + chunk.length > _maxOutstandingBytes) {
      // Falling behind. Stop feeding rather than letting the worker's queue
      // grow: finish() now returns null and the file gets hashed from disk.
      _failed = true;
      _release();
      return;
    }
    _outstandingBytes += chunk.length;
    // The send is queued on the port future, so chunks that arrive before the
    // worker's handshake lands are still delivered, and in order.
    _commandPort.then(
      (port) => port.send(chunk),
      onError: (Object _, StackTrace __) {},
    );
  }

  @override
  Future<String?> finish() {
    if (_failed || _disposed) return Future<String?>.value(null);
    if (!_finished) {
      _finished = true;
      _commandPort.then(
        (port) => port.send(null),
        onError: (Object _, StackTrace __) {
          if (!_result.isCompleted) _result.complete(null);
        },
      );
    }
    return _result.future.whenComplete(_release);
  }

  @override
  void dispose() {
    if (!_result.isCompleted) _result.complete(null);
    _release();
  }

  void _release() {
    if (_disposed) return;
    _disposed = true;
    _replyPort.close();
    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;
  }
}

/// Worker entry point: every message is a chunk to absorb — acknowledged by
/// replying with its length so the sender can bound its queue — and null means
/// "close and reply with the digest".
void _incrementalDigestWorkerEntry(SendPort replyPort) {
  final digestSink = _CollectingDigestSink();
  final inputSink = sha256.startChunkedConversion(digestSink);
  final commandPort = ReceivePort();
  commandPort.listen((Object? message) {
    if (message == null) {
      inputSink.close();
      replyPort.send(digestSink.value?.toString());
      commandPort.close();
      return;
    }
    final chunk = message as Uint8List;
    inputSink.add(chunk);
    replyPort.send(chunk.length);
  });
  replyPort.send(commandPort.sendPort);
}

class _CollectingDigestSink implements Sink<Digest> {
  Digest? value;

  @override
  void add(Digest data) => value = data;

  @override
  void close() {}
}
