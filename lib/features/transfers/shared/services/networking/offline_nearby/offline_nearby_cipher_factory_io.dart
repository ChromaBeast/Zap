import 'package:zap/shared/native/native_crypto_kill_switch.dart';

import 'offline_nearby_cipher.dart';
import 'offline_nearby_cipher_pool.dart';
import 'offline_nearby_native_cipher.dart';

/// Returns the Rust cipher when native crypto is allowed ([allowNative], or the
/// Remote Config kill switch when null) and the bundled library loads,
/// otherwise an [OfflineNearbyCipherPool]. Output is identical.
OfflineNearbyCipher createOfflineNearbyCipher({
  bool? allowNative,
  String? nativeLibraryPath,
}) {
  if (allowNative ?? nativeCryptoAllowed()) {
    final native =
        OfflineNearbyNativeCipher.tryCreate(libraryPath: nativeLibraryPath);
    if (native != null) return native;
  }
  return OfflineNearbyCipherPool();
}
