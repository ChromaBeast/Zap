import 'dart:ffi';
import 'dart:io' show File, Platform;
import 'dart:typed_data';

/// Bindings for the `zap_crypto` Rust library (`native/zap_crypto`).
///
/// Imports `dart:ffi`, so only reach this through a conditional import
/// (`if (dart.library.js_interop)`), never from code compiled for web.
class ZapCryptoLibrary {
  ZapCryptoLibrary._(DynamicLibrary lib)
      : newCipher = lib.lookupFunction<_NewNative, ZapNewFn>('zap_aesgcm_new',
            isLeaf: true),
        freeCipher = lib.lookupFunction<_FreeNative, ZapFreeFn>(
            'zap_aesgcm_free',
            isLeaf: true),
        bufferAlloc = lib.lookupFunction<_AllocNative, ZapAllocFn>(
            'zap_buffer_alloc',
            isLeaf: true),
        bufferWipe = lib.lookupFunction<_WipeNative, ZapWipeFn>(
            'zap_buffer_wipe',
            isLeaf: true),
        bufferFree = lib.lookupFunction<_BufFreeNative, ZapBufFreeFn>(
            'zap_buffer_free',
            isLeaf: true),
        sealFrame = lib.lookupFunction<_FrameNative, ZapFrameFn>(
            'zap_aesgcm_seal_frame',
            isLeaf: true),
        openFrame = lib.lookupFunction<_FrameNative, ZapFrameFn>(
            'zap_aesgcm_open_frame',
            isLeaf: true),
        sealDetached = lib.lookupFunction<_DetachedNative, ZapDetachedFn>(
            'zap_aesgcm_seal_detached',
            isLeaf: true),
        openDetached = lib.lookupFunction<_DetachedNative, ZapDetachedFn>(
            'zap_aesgcm_open_detached',
            isLeaf: true),
        shaNew = lib.lookupFunction<_ShaNewNative, ZapShaNewFn>(
            'zap_sha256_new',
            isLeaf: true),
        shaUpdate = lib.lookupFunction<_ShaUpdateNative, ZapShaUpdateFn>(
            'zap_sha256_update',
            isLeaf: true),
        shaFinish = lib.lookupFunction<_ShaFinishNative, ZapShaFinishFn>(
            'zap_sha256_finish',
            isLeaf: true),
        cipherFinalizer = NativeFinalizer(
            lib.lookup<NativeFunction<_FreeNative>>('zap_aesgcm_free').cast()),
        bufferFinalizer = NativeFinalizer(lib
            .lookup<NativeFunction<_BufFreeNative>>('zap_buffer_free')
            .cast()),
        shaFinalizer = NativeFinalizer(lib
            .lookup<NativeFunction<_FreeNative>>('zap_sha256_free')
            .cast()),
        shaFree = lib.lookupFunction<_FreeNative, ZapFreeFn>('zap_sha256_free',
            isLeaf: true);

  static final Map<String, ZapCryptoLibrary?> _loaded = {};

  final ZapNewFn newCipher;
  final ZapFreeFn freeCipher;
  final ZapAllocFn bufferAlloc;
  final ZapWipeFn bufferWipe;
  final ZapBufFreeFn bufferFree;
  final ZapFrameFn sealFrame;
  final ZapFrameFn openFrame;
  final ZapDetachedFn sealDetached;
  final ZapDetachedFn openDetached;
  final ZapShaNewFn shaNew;
  final ZapShaUpdateFn shaUpdate;
  final ZapShaFinishFn shaFinish;
  final ZapFreeFn shaFree;
  final NativeFinalizer cipherFinalizer;
  final NativeFinalizer bufferFinalizer;
  final NativeFinalizer shaFinalizer;

  /// Opens the library at [path], or the platform default name, once per
  /// isolate. Returns null when it is missing or lacks the expected symbols.
  static ZapCryptoLibrary? tryLoad({String? path}) {
    return _loaded.putIfAbsent(path ?? '', () {
      try {
        return ZapCryptoLibrary._(_open(path));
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
    if (Platform.isMacOS) {
      // scripts/macos_zap_crypto.py embeds a universal dylib in
      // Zap.app/Contents/Frameworks; absent in builds made without Rust.
      final contents = File(Platform.resolvedExecutable).parent.parent.path;
      return DynamicLibrary.open('$contents/Frameworks/libzap_crypto.dylib');
    }
    if (Platform.isIOS) return DynamicLibrary.process();
    return DynamicLibrary.open('libzap_crypto.so');
  }
}

const int nativeOk = 0;
const int nativeErrAuth = -1;
const int nativeNonceBytes = 12;
const int nativeTagBytes = 16;

/// Creates an AES-256-GCM handle for a 32-byte [key], staging the key in a
/// native buffer that the library zeroes on free. Returns [nullptr] on failure.
Pointer<Void> newNativeAesGcm(ZapCryptoLibrary lib, Uint8List key) {
  final staged = lib.bufferAlloc(key.length);
  if (staged == nullptr) return nullptr;
  try {
    staged.asTypedList(key.length).setAll(0, key);
    return lib.newCipher(staged, key.length);
  } finally {
    lib.bufferFree(staged);
  }
}

/// A growable native staging buffer: inputs are copied in, a leaf call runs on
/// native memory, and results are copied out. Zeroed by the library on free.
class NativeScratch implements Finalizable {
  NativeScratch(this._lib);

  final ZapCryptoLibrary _lib;
  final Object _token = Object();
  Pointer<Uint8> _ptr = nullptr;
  int _capacity = 0;

  Pointer<Uint8> get pointer => _ptr;

  /// Ensures at least [bytes] of capacity and returns a typed view of it.
  Uint8List reserve(int bytes) {
    if (bytes > _capacity) {
      free();
      // Chunks are uniformly sized, so one growth step normally covers a
      // whole transfer; headroom avoids regrowing for a slightly longer AAD.
      final capacity = bytes + 256;
      final ptr = _lib.bufferAlloc(capacity);
      if (ptr == nullptr) throw StateError('Native scratch allocation failed.');
      _ptr = ptr;
      _capacity = capacity;
      _lib.bufferFinalizer.attach(this, ptr.cast(), detach: _token);
    }
    return _ptr.asTypedList(bytes);
  }

  /// Zeroes the first [bytes] of the buffer (memset speed, in Rust).
  void wipe(int bytes) {
    if (_ptr != nullptr && bytes > 0) _lib.bufferWipe(_ptr, bytes);
  }

  void free() {
    if (_ptr == nullptr) return;
    _lib.bufferFinalizer.detach(_token);
    _lib.bufferFree(_ptr);
    _ptr = nullptr;
    _capacity = 0;
  }
}

typedef _NewNative = Pointer<Void> Function(Pointer<Uint8>, Size);
typedef ZapNewFn = Pointer<Void> Function(Pointer<Uint8>, int);
typedef _FreeNative = Void Function(Pointer<Void>);
typedef ZapFreeFn = void Function(Pointer<Void>);
typedef _AllocNative = Pointer<Uint8> Function(Size);
typedef ZapAllocFn = Pointer<Uint8> Function(int);
typedef _BufFreeNative = Void Function(Pointer<Uint8>);
typedef _WipeNative = Void Function(Pointer<Uint8>, Size);
typedef ZapWipeFn = void Function(Pointer<Uint8>, int);
typedef ZapBufFreeFn = void Function(Pointer<Uint8>);
typedef _FrameNative = Int32 Function(Pointer<Void>, Pointer<Uint8>, Size,
    Pointer<Uint8>, Pointer<Uint8>, Size, Pointer<Uint8>, Size);
typedef ZapFrameFn = int Function(Pointer<Void>, Pointer<Uint8>, int,
    Pointer<Uint8>, Pointer<Uint8>, int, Pointer<Uint8>, int);
typedef _DetachedNative = Int32 Function(Pointer<Void>, Pointer<Uint8>, Size,
    Pointer<Uint8>, Pointer<Uint8>, Size, Pointer<Uint8>, Pointer<Uint8>);
typedef ZapDetachedFn = int Function(Pointer<Void>, Pointer<Uint8>, int,
    Pointer<Uint8>, Pointer<Uint8>, int, Pointer<Uint8>, Pointer<Uint8>);
typedef _ShaNewNative = Pointer<Void> Function();
typedef ZapShaNewFn = Pointer<Void> Function();
typedef _ShaUpdateNative = Int32 Function(Pointer<Void>, Pointer<Uint8>, Size);
typedef ZapShaUpdateFn = int Function(Pointer<Void>, Pointer<Uint8>, int);
typedef _ShaFinishNative = Int32 Function(Pointer<Void>, Pointer<Uint8>);
typedef ZapShaFinishFn = int Function(Pointer<Void>, Pointer<Uint8>);
