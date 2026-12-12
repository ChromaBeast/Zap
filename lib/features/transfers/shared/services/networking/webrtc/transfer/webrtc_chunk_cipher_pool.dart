import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';

import '../models/webrtc_chunk_cipher.dart';

/// A fixed pool of long-lived isolates that do AES-256-GCM chunk framing for a
/// single derived transfer key.
///
/// This replaces a per-chunk `Isolate.run`, which paid a full isolate spawn and
/// teardown for every frame and re-derived the AES key schedule each time.
/// Each worker here is spawned once per derived key and holds a [SecretKeyData]
/// whose expanded key schedule `package:cryptography` caches after the first
/// frame, so steady-state cost is the cipher itself and two port copies.
///
/// Workers also build and parse the wire frame
/// (`[uint32 BE plainSize][16-byte MAC][cipherText]`) so the main isolate never
/// copies the ciphertext or MAC back out of it.
///
/// Note: this is mutually exclusive with `cryptography_flutter`'s native AES.
/// That plugin dispatches over platform channels, which are only available on
/// the root isolate, so adopting it means deleting this pool rather than
/// layering the two. See `docs/security_audit_nearby_transport.md` (section 7).
class WebRTCChunkCipherPool implements WebRTCChunkCipher {
  WebRTCChunkCipherPool({
    required Uint8List keyBytes,
    required int workerCount,
  }) : _workers = List<_CipherWorker>.unmodifiable(<_CipherWorker>[
          for (var i = 0; i < (workerCount < 1 ? 1 : workerCount); i++)
            _CipherWorker(keyBytes),
        ]);

  final List<_CipherWorker> _workers;
  bool _disposed = false;

  /// Number of isolates backing this pool.
  @override
  int get concurrency => _workers.length;

  @override
  Future<Uint8List> encryptFrame({
    required Uint8List plainChunk,
    required Uint8List nonce,
    required Uint8List aad,
  }) {
    return _leastBusy().submit(
      <Object?>[0, _opEncrypt, plainChunk, nonce, aad],
    );
  }

  @override
  Future<Uint8List> decryptFrame({
    required Uint8List frame,
    required Uint8List nonce,
    required Uint8List aad,
  }) {
    return _leastBusy().submit(
      <Object?>[0, _opDecrypt, frame, nonce, aad],
    );
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    for (final worker in _workers) {
      worker.dispose();
    }
  }

  /// Picks the worker with the fewest requests still outstanding. Chunks are
  /// uniformly sized, so this keeps every isolate busy without tracking bytes.
  _CipherWorker _leastBusy() {
    if (_disposed) {
      throw StateError('WebRTCChunkCipherPool was disposed.');
    }
    var best = _workers.first;
    for (final worker in _workers.skip(1)) {
      if (worker.outstanding < best.outstanding) {
        best = worker;
      }
    }
    return best;
  }
}

const int _opEncrypt = 0;
const int _opDecrypt = 1;

/// Byte offsets of the encrypted chunk frame. The GCM tag is always 16 bytes.
const int _framePlainSizeBytes = 4;
const int _frameMacBytes = 16;
const int _frameHeaderBytes = _framePlainSizeBytes + _frameMacBytes;

class _CipherWorker {
  _CipherWorker(Uint8List keyBytes) {
    _commandPort = _start(keyBytes);
    // A spawn failure must not surface as an unhandled async error; submit()
    // reports it to whichever request is waiting.
    _commandPort.catchError((Object error, StackTrace stackTrace) {
      return Future<SendPort>.error(error, stackTrace);
    });
  }

  late final Future<SendPort> _commandPort;
  final ReceivePort _replyPort = ReceivePort();
  final Map<int, Completer<Uint8List>> _pending = <int, Completer<Uint8List>>{};
  Isolate? _isolate;
  int _nextRequestId = 0;
  int _outstanding = 0;
  bool _disposed = false;

  int get outstanding => _outstanding;

  Future<SendPort> _start(Uint8List keyBytes) async {
    final handshake = Completer<SendPort>();
    _replyPort.listen((Object? message) {
      if (message is SendPort) {
        if (!handshake.isCompleted) handshake.complete(message);
        return;
      }
      final reply = message as List<Object?>;
      final completer = _pending.remove(reply[0] as int);
      if (completer == null || completer.isCompleted) return;
      if (reply[1] == true) {
        completer.complete(reply[2] as Uint8List);
      } else {
        completer.completeError(StateError(reply[2]?.toString() ?? 'unknown'));
      }
    });
    final isolate = await Isolate.spawn(
      _chunkCipherWorkerEntry,
      <Object?>[_replyPort.sendPort, keyBytes],
      debugName: 'webrtc-chunk-cipher',
    );
    if (_disposed) {
      isolate.kill(priority: Isolate.immediate);
    } else {
      _isolate = isolate;
    }
    return handshake.future;
  }

  Future<Uint8List> submit(List<Object?> request) {
    if (_disposed) {
      return Future<Uint8List>.error(
        StateError('WebRTCChunkCipherPool was disposed.'),
      );
    }
    final id = _nextRequestId++;
    request[0] = id;
    final completer = Completer<Uint8List>();
    _pending[id] = completer;
    _outstanding++;
    _commandPort.then(
      (port) => port.send(request),
      onError: (Object error, StackTrace stackTrace) {
        if (_pending.remove(id) != null && !completer.isCompleted) {
          completer.completeError(error, stackTrace);
        }
      },
    );
    return completer.future.whenComplete(() => _outstanding--);
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    final pending = List.of(_pending.values);
    _pending.clear();
    for (final completer in pending) {
      if (!completer.isCompleted) {
        completer.completeError(
          StateError('WebRTCChunkCipherPool was disposed.'),
        );
      }
    }
    _replyPort.close();
    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;
  }
}

/// Worker entry point. Publishes its command port only after the key schedule
/// holder is ready, so every request it then receives is handled synchronously.
void _chunkCipherWorkerEntry(List<Object?> init) {
  final replyPort = init[0] as SendPort;
  final keyBytes = init[1] as Uint8List;
  final algorithm = DartAesGcm.with256bits();

  algorithm.newSecretKeyFromBytes(keyBytes).then((secretKey) {
    // DartAesGcm caches the expanded AES key schedule on the key object this
    // returns, so it is computed once for the whole transfer instead of per
    // chunk.
    final secretKeyData = secretKey as SecretKeyData;
    final commandPort = ReceivePort();
    commandPort.listen((Object? message) {
      if (message == null) {
        commandPort.close();
        return;
      }
      final request = message as List<Object?>;
      final id = request[0] as int;
      try {
        final op = request[1] as int;
        final bytes = request[2] as Uint8List;
        final nonce = request[3] as Uint8List;
        final aad = request[4] as Uint8List;
        if (op == _opEncrypt) {
          replyPort.send(<Object?>[
            id,
            true,
            _encryptToFrame(algorithm, secretKeyData, bytes, nonce, aad),
          ]);
        } else if (op == _opDecrypt) {
          replyPort.send(<Object?>[
            id,
            true,
            _decryptFromFrame(algorithm, secretKeyData, bytes, nonce, aad),
          ]);
        } else {
          replyPort.send(<Object?>[id, false, 'Unknown cipher op $op']);
        }
      } catch (e) {
        replyPort.send(<Object?>[id, false, e.toString()]);
      }
    });
    replyPort.send(commandPort.sendPort);
  });
}

Uint8List _encryptToFrame(
  DartAesGcm algorithm,
  SecretKeyData secretKeyData,
  Uint8List plainChunk,
  Uint8List nonce,
  Uint8List aad,
) {
  final box = algorithm.encryptSync(
    plainChunk,
    secretKeyData: secretKeyData,
    nonce: nonce,
    aad: aad,
  );
  final mac = box.mac.bytes;
  final cipherText = box.cipherText;
  final frame =
      Uint8List(_framePlainSizeBytes + mac.length + cipherText.length);
  ByteData.sublistView(frame, 0, _framePlainSizeBytes)
      .setUint32(0, plainChunk.length, Endian.big);
  frame.setRange(_framePlainSizeBytes, _framePlainSizeBytes + mac.length, mac);
  frame.setRange(_framePlainSizeBytes + mac.length, frame.length, cipherText);
  return frame;
}

Uint8List _decryptFromFrame(
  DartAesGcm algorithm,
  SecretKeyData secretKeyData,
  Uint8List frame,
  Uint8List nonce,
  Uint8List aad,
) {
  if (frame.length < _frameHeaderBytes) {
    throw const FormatException('Encrypted WebRTC chunk frame is too short.');
  }
  // sublistView, not sublist: these are views onto the frame the port already
  // copied in, so decryption adds no further copy of the ciphertext.
  final plain = algorithm.decryptSync(
    SecretBox(
      Uint8List.sublistView(frame, _frameHeaderBytes),
      nonce: nonce,
      mac: Mac(Uint8List.sublistView(
          frame, _framePlainSizeBytes, _frameHeaderBytes)),
    ),
    secretKeyData: secretKeyData,
    aad: aad,
  );
  return plain is Uint8List ? plain : Uint8List.fromList(plain);
}
