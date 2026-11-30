/// Crypto backends for the nearby transport: Rust where bundled and allowed,
/// pure Dart otherwise. Exposes [createOfflineNearbyCipher], the
/// [OfflineNearbyCipher] it returns, and `startSha256Conversion` for the
/// upload checksum. Web never imports `dart:ffi`.
library;

export 'package:zap/shared/native/native_crypto_kill_switch.dart'
    show nativeCryptoAllowed;
export 'package:zap/shared/native/native_sha256.dart'
    show startSha256Conversion;

export 'offline_nearby_cipher.dart';
export 'offline_nearby_cipher_factory_io.dart'
    if (dart.library.js_interop) 'offline_nearby_cipher_factory_web.dart';
