import 'dart:ffi';
import 'dart:io' show Platform;
import 'dart:typed_data';

import '../models/webrtc_chunk_cipher.dart';

/// Native (Rust, `native/zap_crypto`) AES-256-GCM chunk framing.
///
/// PROTOTYPE: not wired into the transfer path yet. It produces byte-identical
/// frames to [WebRTCChunkCipherPool] (`[uint32 BE plainSize][16-byte MAC]
/// [cipherText]`), so either side of a transfer can use either implementation.
///
/// Each call copies the nonce, AAD and chunk into one reusable native scratch
/// buffer, runs a synchronous leaf FFI call, and copies the result out: two
/// memcpys per chunk and no per-chunk native allocation. With hardware AES a
/// 256 KiB chunk takes well under a millisecond, so this runs on the calling
/// isolate with [concurrency] 1 rather than a pool. Unlike
/// `cryptography_flutter`, FFI works on any isolate, so it could also back the
/// pool's workers if the root isolate turns out to be the wrong place.
class WebRTCNativeChunkCipher implements WebRTCChunkCipher, Finalizable {
  WebRTCNativeChunkCipher._(this._lib, this._handle) {
    _lib.cipherFinalizer.attach(this, _handle.cast(), detach: _handleToken);
  }

  /// Creates a cipher for [keyBytes], or returns null when the native library
  /// is unavailable or rejects the key, so callers can fall back to the pool.
  static WebRTCNativeChunkCipher? tryCreate(
    Uint8List keyBytes, {
    String? libraryPath,
  }) {
    final lib = _ZapCryptoLibrary.tryLoad(path: libraryPath);
    if (lib == null || keyBytes.length != 32) return null;
    final keyBuffer = lib.bufferAlloc(keyBytes.length);
    if (keyBuffer == nullptr) return null;
    try {
      keyBuffer.asTypedList(keyBytes.length).setAll(0, keyBytes);
      final handle = lib.newCipher(keyBuffer, keyBytes.length);
      if (handle == nullptr) return null;
      return WebRTCNativeChunkCipher._(lib, handle);
    } finally {
      lib.bufferFree(keyBuffer); // zeroes the staged key before freeing
    }
  }

  final _ZapCryptoLibrary _lib;
  final Pointer<Void> _handle;
  final Object _handleToken = Object();
  final Object _scratchToken = Object();
  Pointer<Uint8> _scratch = nullptr;
  int _scratchCapacity = 0;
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
        throw StateError(const FormatException(
                'Encrypted WebRTC chunk frame is too short.')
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
    if (nonce.length != _nonceBytes) {
      throw ArgumentError.value(nonce.length, 'nonce', 'must be 12 bytes');
    }
    // Scratch layout: [nonce][aad][input][output].
    final aadAt = _nonceBytes;
    final inputAt = aadAt + aad.length;
    final outputAt = inputAt + input.length;
    final total = outputAt + outputLength;
    final view = _reserve(total).asTypedList(total)
      ..setRange(0, _nonceBytes, nonce)
      ..setRange(aadAt, inputAt, aad)
      ..setRange(inputAt, outputAt, input);

    final call = seal ? _lib.sealFrame : _lib.openFrame;
    final rc = call(_handle, _scratch + inputAt, input.length, _scratch,
        _scratch + aadAt, aad.length, _scratch + outputAt, outputLength);
    if (rc == _ok) return view.sublist(outputAt, total);
    view.fillRange(inputAt, total, 0);
    if (rc == _errAuth) {
      // Same text the pool's workers surface for a failed tag check.
      throw StateError('SecretBoxAuthenticationError: wrong MAC');
    }
    throw StateError('Native chunk cipher failed ($rc).');
  }

  Pointer<Uint8> _reserve(int bytes) {
    if (bytes <= _scratchCapacity) return _scratch;
    _freeScratch();
    // Chunks are uniformly sized, so one growth step normally covers a whole
    // transfer; headroom avoids regrowing for a slightly longer AAD.
    final capacity = bytes + 256;
    final scratch = _lib.bufferAlloc(capacity);
    if (scratch == nullptr) throw StateError('Native scratch allocation failed.');
    _scratch = scratch;
    _scratchCapacity = capacity;
    _lib.bufferFinalizer.attach(this, scratch.cast(), detach: _scratchToken);
    return scratch;
  }

  void _freeScratch() {
    if (_scratch == nullptr) return;
    _lib.bufferFinalizer.detach(_scratchToken);
    _lib.bufferFree(_scratch);
    _scratch = nullptr;
    _scratchCapacity = 0;
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _freeScratch();
    _lib.cipherFinalizer.detach(_handleToken);
    _lib.freeCipher(_handle);
  }
}

const int _ok = 0;
const int _errAuth = -1;
const int _nonceBytes = 12;
const int _frameHeaderBytes = 4 + 16;

typedef _NewNative = Pointer<Void> Function(Pointer<Uint8>, Size);
typedef _NewDart = Pointer<Void> Function(Pointer<Uint8>, int);
typedef _FreeNative = Void Function(Pointer<Void>);
typedef _FreeDart = void Function(Pointer<Void>);
typedef _AllocNative = Pointer<Uint8> Function(Size);
typedef _AllocDart = Pointer<Uint8> Function(int);
typedef _BufFreeNative = Void Function(Pointer<Uint8>);
typedef _BufFreeDart = void Function(Pointer<Uint8>);
typedef _FrameNative = Int32 Function(Pointer<Void>, Pointer<Uint8>, Size,
    Pointer<Uint8>, Pointer<Uint8>, Size, Pointer<Uint8>, Size);
typedef _FrameDart = int Function(Pointer<Void>, Pointer<Uint8>, int,
    Pointer<Uint8>, Pointer<Uint8>, int, Pointer<Uint8>, int);

/// Bindings for the `zap_crypto` shared library, loaded once per isolate.
class _ZapCryptoLibrary {
  _ZapCryptoLibrary._(DynamicLibrary lib)
      : newCipher = lib.lookupFunction<_NewNative, _NewDart>('zap_aesgcm_new',
            isLeaf: true),
        freeCipher = lib.lookupFunction<_FreeNative, _FreeDart>(
            'zap_aesgcm_free',
            isLeaf: true),
        bufferAlloc = lib.lookupFunction<_AllocNative, _AllocDart>(
            'zap_buffer_alloc',
            isLeaf: true),
        bufferFree = lib.lookupFunction<_BufFreeNative, _BufFreeDart>(
            'zap_buffer_free',
            isLeaf: true),
        sealFrame = lib.lookupFunction<_FrameNative, _FrameDart>(
            'zap_aesgcm_seal_frame',
            isLeaf: true),
        openFrame = lib.lookupFunction<_FrameNative, _FrameDart>(
            'zap_aesgcm_open_frame',
            isLeaf: true),
        cipherFinalizer = NativeFinalizer(
            lib.lookup<NativeFunction<_FreeNative>>('zap_aesgcm_free').cast()),
        bufferFinalizer = NativeFinalizer(lib
            .lookup<NativeFunction<_BufFreeNative>>('zap_buffer_free')
            .cast());

  static final Map<String, _ZapCryptoLibrary?> _loaded = {};

  final _NewDart newCipher;
  final _FreeDart freeCipher;
  final _AllocDart bufferAlloc;
  final _BufFreeDart bufferFree;
  final _FrameDart sealFrame;
  final _FrameDart openFrame;
  final NativeFinalizer cipherFinalizer;
  final NativeFinalizer bufferFinalizer;

  /// Opens the library at [path], or the platform default name. Returns null
  /// when it is missing or lacks the expected symbols.
  static _ZapCryptoLibrary? tryLoad({String? path}) {
    return _loaded.putIfAbsent(path ?? '', () {
      try {
        return _ZapCryptoLibrary._(_open(path));
      } on ArgumentError {
        return null;
      } on UnsupportedError {
        return null;
      }
    });
  }

  static DynamicLibrary _open(String? path) {
    if (path != null) return DynamicLibrary.open(path);
    if (Platform.isWindows) return DynamicLibrary.open('zap_crypto.dll');
    if (Platform.isIOS || Platform.isMacOS) return DynamicLibrary.process();
    return DynamicLibrary.open('libzap_crypto.so');
  }
}
