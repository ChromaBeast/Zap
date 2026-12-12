import 'dart:convert';
import 'dart:ffi';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import 'native_crypto_kill_switch.dart';
import 'zap_crypto_library.dart';

/// Starts a chunked SHA-256 that delivers one [Digest] to [output] on close,
/// exactly like `sha256.startChunkedConversion(output)`. Uses Rust when native
/// crypto is allowed ([allowNative], or the Remote Config kill switch when
/// null) and the library loads. Worker isolates have no Firebase, so they
/// should pass the main isolate's decision explicitly.
ByteConversionSink startSha256Conversion(
  Sink<Digest> output, {
  bool? allowNative,
  String? libraryPath,
}) {
  final native = (allowNative ?? nativeCryptoAllowed())
      ? NativeSha256.tryCreate(libraryPath: libraryPath)
      : null;
  if (native == null) return sha256.startChunkedConversion(output);
  return _NativeSha256Sink(native, output);
}

/// A running SHA-256 in the Rust library, fed on the calling isolate.
class NativeSha256 implements Finalizable {
  NativeSha256._(this._lib, this._handle) : _scratch = NativeScratch(_lib) {
    _lib.shaFinalizer.attach(this, _handle.cast(), detach: _token);
  }

  /// Returns null when the native library is unavailable.
  static NativeSha256? tryCreate({String? libraryPath}) {
    final lib = ZapCryptoLibrary.tryLoad(path: libraryPath);
    if (lib == null) return null;
    final handle = lib.shaNew();
    if (handle == nullptr) return null;
    return NativeSha256._(lib, handle);
  }

  final ZapCryptoLibrary _lib;
  final Pointer<Void> _handle;
  final NativeScratch _scratch;
  final Object _token = Object();
  bool _closed = false;

  /// Appends [bytes] in order.
  void add(List<int> bytes) {
    if (_closed) throw StateError('NativeSha256 is closed.');
    if (bytes.isEmpty) return;
    // Large inputs are staged in slices so the scratch buffer stays bounded.
    for (var start = 0; start < bytes.length; start += _sliceBytes) {
      final end = start + _sliceBytes < bytes.length
          ? start + _sliceBytes
          : bytes.length;
      final length = end - start;
      _scratch.reserve(length).setRange(0, length, bytes, start);
      final rc = _lib.shaUpdate(_handle, _scratch.pointer, length);
      // File bytes are absorbed; do not leave them staged in native memory.
      _scratch.wipe(length);
      if (rc != nativeOk) throw StateError('Native SHA-256 failed ($rc).');
    }
  }

  /// Returns the digest and releases native memory. Further use throws.
  Digest close() {
    if (_closed) throw StateError('NativeSha256 is closed.');
    final view = _scratch.reserve(_digestBytes);
    final rc = _lib.shaFinish(_handle, _scratch.pointer);
    final bytes = Uint8List.fromList(view);
    dispose();
    if (rc != nativeOk) throw StateError('Native SHA-256 failed ($rc).');
    return Digest(bytes);
  }

  /// Abandons the digest. Safe to call twice.
  void dispose() {
    if (_closed) return;
    _closed = true;
    _scratch.free();
    _lib.shaFinalizer.detach(_token);
    _lib.shaFree(_handle);
  }
}

const int _digestBytes = 32;
const int _sliceBytes = 1024 * 1024;

class _NativeSha256Sink extends ByteConversionSink {
  _NativeSha256Sink(this._native, this._output);

  final NativeSha256 _native;
  final Sink<Digest> _output;
  bool _closed = false;

  @override
  void add(List<int> chunk) => _native.add(chunk);

  @override
  void addSlice(List<int> chunk, int start, int end, bool isLast) {
    _native.add(start == 0 && end == chunk.length
        ? chunk
        : (chunk is Uint8List
            ? Uint8List.sublistView(chunk, start, end)
            : chunk.sublist(start, end)));
    if (isLast) close();
  }

  @override
  void close() {
    if (_closed) return;
    _closed = true;
    _output.add(_native.close());
    _output.close();
  }
}
