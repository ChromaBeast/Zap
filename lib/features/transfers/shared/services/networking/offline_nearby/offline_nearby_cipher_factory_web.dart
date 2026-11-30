import 'offline_nearby_cipher.dart';
import 'offline_nearby_cipher_pool.dart';

/// Web encrypts nearby payloads with `AesGcm` directly and does not reach this;
/// the pool is returned only to keep the signature identical.
OfflineNearbyCipher createOfflineNearbyCipher({
  bool? allowNative,
  String? nativeLibraryPath,
}) =>
    OfflineNearbyCipherPool();
