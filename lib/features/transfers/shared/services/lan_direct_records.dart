import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:typed_data';

import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_chunk_cipher.dart';

/// Builds the 12-byte AES-GCM nonce for record [counter]. Every record has its
/// own counter value, so records can be neither replayed nor reordered.
Uint8List lanRecordNonce(int counter) {
  final nonce = Uint8List(12);
  ByteData.sublistView(nonce).setUint64(4, counter, Endian.big);
  return nonce;
}

final Uint8List _recordAad = Uint8List.fromList(utf8.encode('zap-lan-rec-v1'));

/// Largest plaintext a record may carry: one file chunk.
const int lanRecordMaxPlainBytes = 1024 * 1024;

/// Encrypts outgoing bytes into length-prefixed records, keeping their order.
class LanRecordSealer {
  LanRecordSealer(this._cipher, this._write);

  final WebRTCChunkCipher _cipher;
  final void Function(Uint8List bytes) _write;
  int _counter = 0;
  Future<void> _tail = Future<void>.value();
  Object? _error;

  /// Encrypts [plain] and queues it after everything added before it.
  void add(List<int> plain) {
    var offset = 0;
    final bytes = plain is Uint8List ? plain : Uint8List.fromList(plain);
    do {
      final end = offset + lanRecordMaxPlainBytes < bytes.length
          ? offset + lanRecordMaxPlainBytes
          : bytes.length;
      _addRecord(Uint8List.sublistView(bytes, offset, end));
      offset = end;
    } while (offset < bytes.length);
  }

  void _addRecord(Uint8List plain) {
    final sealed = _cipher.encryptFrame(
      plainChunk: Uint8List.fromList(plain),
      nonce: lanRecordNonce(_counter++),
      aad: _recordAad,
    );
    sealed.ignore();
    _tail = _tail.then((_) async {
      final frame = await sealed;
      if (_error != null) return;
      final header = Uint8List(4);
      ByteData.sublistView(header).setUint32(0, frame.length, Endian.big);
      _write(header);
      _write(frame);
    }).catchError((Object error) {
      _error ??= error;
    });
  }

  /// Completes once every added record has been handed to the socket.
  Future<void> drain() async {
    await _tail;
    final error = _error;
    if (error != null) throw error;
  }

  void dispose() => _cipher.dispose();
}

/// Parses and decrypts incoming records, handing out plaintext in order.
class LanRecordOpener {
  LanRecordOpener(this._cipher, {required this.onPlain, required this.onError});

  final WebRTCChunkCipher _cipher;
  final void Function(Uint8List plain) onPlain;
  final void Function(Object error) onError;
  final Queue<Uint8List> _raw = Queue<Uint8List>();
  int _rawBytes = 0;
  int _inFlightBytes = 0;
  int _counter = 0;
  bool _failed = false;
  Future<void> _tail = Future<void>.value();

  /// Bytes received but not yet handed out as plaintext.
  int get pendingBytes => _rawBytes + _inFlightBytes;

  /// Completes once every complete record received so far is handed out.
  Future<void> get idle => _tail;

  void add(Uint8List data) {
    if (_failed || data.isEmpty) return;
    _raw.addLast(data);
    _rawBytes += data.length;
    _drainRecords();
  }

  void _drainRecords() {
    while (!_failed && _rawBytes >= 4) {
      final header = _peek(4);
      final length = ByteData.sublistView(header).getUint32(0, Endian.big);
      if (length < 20 || length > lanRecordMaxPlainBytes + 64) {
        _fail(const FormatException('Invalid LAN record length.'));
        return;
      }
      if (_rawBytes < 4 + length) return;
      _take(4);
      final frame = _take(length);
      final opened = _cipher.decryptFrame(
        frame: frame,
        nonce: lanRecordNonce(_counter++),
        aad: _recordAad,
      );
      opened.ignore();
      _inFlightBytes += length;
      _tail = _tail.then((_) async {
        if (_failed) return;
        try {
          final plain = await opened;
          _inFlightBytes -= length;
          if (!_failed) onPlain(plain);
        } catch (error) {
          _fail(error);
        }
      });
    }
  }

  void _fail(Object error) {
    if (_failed) return;
    _failed = true;
    _raw.clear();
    _rawBytes = 0;
    onError(error);
  }

  Uint8List _peek(int count) {
    final out = Uint8List(count);
    var copied = 0;
    for (final chunk in _raw) {
      final n = chunk.length < count - copied ? chunk.length : count - copied;
      out.setRange(copied, copied + n, chunk);
      copied += n;
      if (copied == count) break;
    }
    return out;
  }

  Uint8List _take(int count) {
    final out = Uint8List(count);
    var copied = 0;
    while (copied < count) {
      final first = _raw.first;
      final needed = count - copied;
      if (first.length <= needed) {
        out.setRange(copied, copied + first.length, first);
        copied += first.length;
        _raw.removeFirst();
      } else {
        out.setRange(copied, count, first);
        _raw.removeFirst();
        _raw.addFirst(Uint8List.sublistView(first, needed));
        copied = count;
      }
    }
    _rawBytes -= count;
    return out;
  }

  void dispose() => _cipher.dispose();
}
