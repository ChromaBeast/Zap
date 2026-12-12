import 'dart:ffi';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart'
    show SecretBoxAuthenticationError;
import 'package:zap/shared/native/zap_crypto_library.dart';

import 'offline_nearby_cipher.dart';

/// Rust AES-256-GCM for nearby chunks. Same ciphertext, tag and errors as
/// [OfflineNearbyCipherPool], so either peer can use either implementation.
///
/// Keys arrive per request but stay the same for a session, so the expanded
/// key schedule for the most recent key is cached and rebuilt only when the
/// key changes. Calls are synchronous on the calling isolate.
class OfflineNearbyNativeCipher implements OfflineNearbyCipher, Finalizable {
  OfflineNearbyNativeCipher._(this._lib) : _scratch = NativeScratch(_lib);

  /// Returns null when the native library is unavailable.
  static OfflineNearbyNativeCipher? tryCreate({String? libraryPath}) {
    final lib = ZapCryptoLibrary.tryLoad(path: libraryPath);
    return lib == null ? null : OfflineNearbyNativeCipher._(lib);
  }

  final ZapCryptoLibrary _lib;
  final NativeScratch _scratch;
  final Object _handleToken = Object();
  Pointer<Void> _handle = nullptr;
  Uint8List? _handleKey;
  bool _disposed = false;

  @override
  bool get isNative => true;

  @override
  Future<List<Uint8List>> encrypt({
    required Uint8List key,
    required Uint8List bytes,
    required Uint8List nonce,
    required Uint8List aad,
  }) {
    return Future<List<Uint8List>>.sync(() {
      final out = _run(key, bytes, nonce, aad, mac: null);
      return <Uint8List>[Uint8List.fromList(nonce), out[0], out[1]];
    });
  }

  @override
  Future<List<Uint8List>> decrypt({
    required Uint8List key,
    required Uint8List bytes,
    required Uint8List nonce,
    required Uint8List aad,
    required Uint8List mac,
  }) {
    return Future<List<Uint8List>>.sync(
        () => _run(key, bytes, nonce, aad, mac: mac));
  }

  /// Seals when [mac] is null (returns `[cipherText, tag]`), otherwise opens
  /// (returns `[plainText]`).
  List<Uint8List> _run(
      Uint8List key, Uint8List bytes, Uint8List nonce, Uint8List aad,
      {required Uint8List? mac}) {
    if (_disposed) throw StateError('Cipher worker disposed');
    if (nonce.length != nativeNonceBytes) {
      throw ArgumentError.value(nonce.length, 'nonce', 'must be 12 bytes');
    }
    if (mac != null && mac.length != nativeTagBytes) {
      throw SecretBoxAuthenticationError();
    }
    final handle = _handleFor(key);
    // Scratch layout: [nonce][aad][input][tag][output].
    const aadAt = nativeNonceBytes;
    final inputAt = aadAt + aad.length;
    final tagAt = inputAt + bytes.length;
    final outputAt = tagAt + nativeTagBytes;
    final total = outputAt + bytes.length;
    final view = _scratch.reserve(total)
      ..setRange(0, nativeNonceBytes, nonce)
      ..setRange(aadAt, inputAt, aad)
      ..setRange(inputAt, tagAt, bytes);
    if (mac != null) view.setRange(tagAt, outputAt, mac);
    final base = _scratch.pointer;

    final rc = mac == null
        ? _lib.sealDetached(handle, base + inputAt, bytes.length, base,
            base + aadAt, aad.length, base + outputAt, base + tagAt)
        : _lib.openDetached(handle, base + inputAt, bytes.length, base,
            base + aadAt, aad.length, base + tagAt, base + outputAt);
    if (rc == nativeOk) {
      final output = view.sublist(outputAt, total);
      final result = mac == null
          ? <Uint8List>[output, view.sublist(tagAt, outputAt)]
          : <Uint8List>[output];
      // Results are copied out; leave no plaintext staged between requests.
      _scratch.wipe(total);
      return result;
    }
    _scratch.wipe(total);
    if (rc == nativeErrAuth) throw SecretBoxAuthenticationError();
    throw StateError('Native nearby cipher failed ($rc).');
  }

  Pointer<Void> _handleFor(Uint8List key) {
    final cached = _handleKey;
    if (_handle != nullptr && cached != null && _sameBytes(cached, key)) {
      return _handle;
    }
    if (key.length != 32) {
      throw ArgumentError.value(key.length, 'key', 'must be 32 bytes');
    }
    _freeHandle();
    final handle = newNativeAesGcm(_lib, key);
    if (handle == nullptr) throw StateError('Native cipher rejected the key.');
    _handle = handle;
    _handleKey = Uint8List.fromList(key);
    _lib.cipherFinalizer.attach(this, handle.cast(), detach: _handleToken);
    return handle;
  }

  void _freeHandle() {
    if (_handle == nullptr) return;
    _lib.cipherFinalizer.detach(_handleToken);
    _lib.freeCipher(_handle);
    _handle = nullptr;
    _handleKey?.fillRange(0, _handleKey!.length, 0);
    _handleKey = null;
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _freeHandle();
    _scratch.free();
  }
}

bool _sameBytes(Uint8List a, Uint8List b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
