import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';

import 'offline_nearby_cipher.dart';

/// Long-lived workers for nearby AES-GCM chunks. Keys stay scoped to requests.
class OfflineNearbyCipherPool implements OfflineNearbyCipher {
  OfflineNearbyCipherPool({int workers = 2})
      : _workers = List.generate(workers, (_) => _CipherWorker());

  final List<_CipherWorker> _workers;
  int _next = 0;

  @override
  bool get isNative => false;

  @override
  Future<List<Uint8List>> encrypt({
    required Uint8List key,
    required Uint8List bytes,
    required Uint8List nonce,
    required Uint8List aad,
  }) =>
      _submit(0, key, bytes, nonce, aad, null);

  @override
  Future<List<Uint8List>> decrypt({
    required Uint8List key,
    required Uint8List bytes,
    required Uint8List nonce,
    required Uint8List aad,
    required Uint8List mac,
  }) =>
      _submit(1, key, bytes, nonce, aad, mac);

  Future<List<Uint8List>> _submit(int operation, Uint8List key, Uint8List bytes,
      Uint8List nonce, Uint8List aad, Uint8List? mac) {
    final worker = _workers[_next++ % _workers.length];
    return worker.submit([operation, key, bytes, nonce, aad, mac]);
  }

  @override
  void dispose() {
    for (final worker in _workers) {
      worker.dispose();
    }
  }
}

class _CipherWorker {
  _CipherWorker() {
    _port = _start();
    // A worker disposed before its spawn completes fails _start; submit()
    // still sees that error, but it must not surface as an unhandled one.
    _port.ignore();
  }

  final ReceivePort _responses = ReceivePort();
  final Map<int, Completer<List<Uint8List>>> _pending = {};
  late final Future<SendPort> _port;
  Isolate? _isolate;
  int _nextId = 0;
  bool _disposed = false;

  Future<SendPort> _start() async {
    final ready = Completer<SendPort>();
    _responses.listen((message) {
      if (message is SendPort) {
        if (!ready.isCompleted) ready.complete(message);
        return;
      }
      final response = message as List<Object?>;
      final pending = _pending.remove(response[0] as int);
      if (pending == null) return;
      if (response[1] == true) {
        pending.complete((response[2] as List).cast<Uint8List>());
      } else if (response[2] == 'auth') {
        pending.completeError(SecretBoxAuthenticationError());
      } else {
        pending.completeError(StateError(response[2].toString()));
      }
    });
    final isolate = await Isolate.spawn(_cipherEntry, _responses.sendPort);
    if (_disposed) {
      isolate.kill(priority: Isolate.immediate);
      throw StateError('Cipher worker disposed');
    }
    _isolate = isolate;
    return ready.future;
  }

  Future<List<Uint8List>> submit(List<Object?> request) async {
    if (_disposed) throw StateError('Cipher worker disposed');
    final id = _nextId++;
    final pending = Completer<List<Uint8List>>();
    _pending[id] = pending;
    try {
      final port = await _port;
      if (_disposed) throw StateError('Cipher worker disposed');
      port.send([id, ...request]);
      return await pending.future;
    } catch (_) {
      _pending.remove(id);
      rethrow;
    }
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    for (final pending in _pending.values) {
      if (!pending.isCompleted) pending.completeError(StateError('Disposed'));
    }
    _pending.clear();
    _responses.close();
    _isolate?.kill(priority: Isolate.immediate);
  }
}

void _cipherEntry(SendPort reply) {
  final input = ReceivePort();
  reply.send(input.sendPort);
  final cipher = DartAesGcm.with256bits();
  input.listen((message) {
    final data = message as List<Object?>;
    final id = data[0] as int;
    try {
      final key = SecretKeyData(data[2] as Uint8List);
      final bytes = data[3] as Uint8List;
      final nonce = data[4] as Uint8List;
      final aad = data[5] as Uint8List;
      if (data[1] == 0) {
        final box = cipher.encryptSync(bytes,
            secretKeyData: key, nonce: nonce, aad: aad);
        reply.send([
          id,
          true,
          [
            Uint8List.fromList(box.nonce),
            Uint8List.fromList(box.cipherText),
            Uint8List.fromList(box.mac.bytes),
          ]
        ]);
      } else {
        final plain = cipher.decryptSync(
            SecretBox(bytes, nonce: nonce, mac: Mac(data[6] as Uint8List)),
            secretKeyData: key,
            aad: aad);
        reply.send([
          id,
          true,
          [Uint8List.fromList(plain)]
        ]);
      }
    } on SecretBoxAuthenticationError {
      reply.send([id, false, 'auth']);
    } catch (error) {
      reply.send([id, false, error.toString()]);
    }
  });
}
