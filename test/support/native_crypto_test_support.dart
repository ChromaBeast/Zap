import 'dart:io';

/// Where `cargo build --release` in `native/zap_crypto` leaves the library.
String nativeCryptoLibraryPath() {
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
