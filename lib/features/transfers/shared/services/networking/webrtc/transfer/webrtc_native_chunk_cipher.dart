import 'dart:ffi';
import 'dart:typed_data';

import 'package:zap/shared/native/zap_crypto_library.dart';

import '../models/webrtc_chunk_cipher.dart';

/// Native (Rust, `native/zap_crypto`) AES-256-GCM chunk framing.
///
/// Produces byte-identical frames to [WebRTCChunkCipherPool]
/// (`[uint32 BE plainSize][16-byte MAC][cipherText]`), so either side of a
/// transfer can use either implementation.
///
/// Each call copies the nonce, AAD and chunk into one reusable native scratch
/// buffer, runs a synchronous leaf FFI call, and copies the result out: two
/// memcpys per chunk and no per-chunk native allocation. With hardware AES a
/// 256 KiB chunk takes well under a millisecond, so this runs on the calling
/// isolate with [concurrency] 1 rather than a pool.
class WebRTCNativeChunkCipher implements WebRTCChunkCipher, Finalizable {
  WebRTCNativeChunkCipher._(this._lib, this._handle)
      : _scratch = NativeScratch(_lib) {
    _lib.cipherFinalizer.attach(this, _handle.cast(), detach: _handleToken);
  }

  /// Creates a cipher for [keyBytes], or returns null when the native library
  /// is unavailable or rejects the key, so callers can fall back to the pool.
  static WebRTCNativeChunkCipher? tryCreate(
    Uint8List keyBytes, {
    String? libraryPath,
  }) {
    final lib = ZapCryptoLibrary.tryLoad(path: libraryPath);
    if (lib == null || keyBytes.length != 32) return null;
    final handle = newNativeAesGcm(lib, keyBytes);
    if (handle == nullptr) return null;
    return WebRTCNativeChunkCipher._(lib, handle);
  }

  final ZapCryptoLibrary _lib;
  final Pointer<Void> _handle;
  final NativeScratch _scratch;
  final Object _handleToken = Object();
  bool _disposed = false;

  @override
  int get concurrency => 1;

  @override
  Future<Uint8List> encryptFrame({
    required Uint8List plainChunk,
    required Uint8List nonce,
    required Uint8List aad,
  }) {
    return Future<Uint8List>.sync(() => _run(
          seal: true,
          input: plainChunk,
          outputLength: plainChunk.length + _frameHeaderBytes,
          nonce: nonce,
          aad: aad,
        ));
  }

  @override
  Future<Uint8List> decryptFrame({
    required Uint8List frame,
    required Uint8List nonce,
    required Uint8List aad,
  }) {
    return Future<Uint8List>.sync(() {
      if (frame.length < _frameHeaderBytes) {
        throw StateError(
            const FormatException('Encrypted WebRTC chunk frame is too short.')
                .toString());
      }
      return _run(
        seal: false,
        input: frame,
        outputLength: frame.length - _frameHeaderBytes,
        nonce: nonce,
        aad: aad,
      );
    });
  }

  Uint8List _run({
    required bool seal,
    required Uint8List input,
    required int outputLength,
    required Uint8List nonce,
    required Uint8List aad,
  }) {
    if (_disposed) throw StateError('WebRTCNativeChunkCipher was disposed.');
    if (nonce.length != nativeNonceBytes) {
      throw ArgumentError.value(nonce.length, 'nonce', 'must be 12 bytes');
    }
    // Scratch layout: [nonce][aad][input][output].
    const aadAt = nativeNonceBytes;
    final inputAt = aadAt + aad.length;
    final outputAt = inputAt + input.length;
    final total = outputAt + outputLength;
    final view = _scratch.reserve(total)
      ..setRange(0, nativeNonceBytes, nonce)
      ..setRange(aadAt, inputAt, aad)
      ..setRange(inputAt, outputAt, input);
    final base = _scratch.pointer;

    final call = seal ? _lib.sealFrame : _lib.openFrame;
    final rc = call(_handle, base + inputAt, input.length, base, base + aadAt,
        aad.length, base + outputAt, outputLength);
    if (rc == nativeOk) {
      final output = view.sublist(outputAt, total);
      // Copied out; leave no plaintext staged between chunks.
      _scratch.wipe(total);
      return output;
    }
    _scratch.wipe(total);
    if (rc == nativeErrAuth) {
      // Same text the pool's workers surface for a failed tag check.
      throw StateError('SecretBoxAuthenticationError: wrong MAC');
    }
    throw StateError('Native chunk cipher failed ($rc).');
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _scratch.free();
    _lib.cipherFinalizer.detach(_handleToken);
    _lib.freeCipher(_handle);
  }
}

const int _frameHeaderBytes = 4 + 16;
