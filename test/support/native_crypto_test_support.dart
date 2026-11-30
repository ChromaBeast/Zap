import 'dart:io';

/// Where `cargo build --release` in `native/zap_crypto` leaves the library, or
/// the path in `ZAP_CRYPTO_LIB` when set (useful when that build is locked).
String nativeCryptoLibraryPath() {
  final override = Platform.environment['ZAP_CRYPTO_LIB'];
  if (override != null && override.isNotEmpty) return override;
  final name = Platform.isWindows
      ? 'zap_crypto.dll'
      : Platform.isMacOS
          ? 'libzap_crypto.dylib'
          : 'libzap_crypto.so';
  return 'native/zap_crypto/target/release/$name';
}

/// A skip reason when the native library has not been built, else null.
String? nativeCryptoSkipReason() => File(nativeCryptoLibraryPath()).existsSync()
    ? null
    : 'zap_crypto not built; run `cargo build --release` in native/zap_crypto';
