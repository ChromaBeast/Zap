import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';

/// Remote Config boolean that turns all Rust crypto off (AES-GCM chunk ciphers
/// and SHA-256), so transfers fall back to the pure-Dart implementations without
/// shipping a release. Absent or false means native is used where it loads.
const String disableNativeCryptoKey = 'disable_native_crypto';

/// Whether native crypto may be used. Never throws: when Firebase is
/// not ready or Remote Config fails, native stays allowed, because the wire
/// format is identical and the native library still falls back by itself.
bool nativeCryptoAllowed({FirebaseRemoteConfig? remoteConfig}) {
  try {
    if (remoteConfig == null && Firebase.apps.isEmpty) return true;
    final config = remoteConfig ?? FirebaseRemoteConfig.instance;
    return !config.getBool(disableNativeCryptoKey);
  } catch (_) {
    return true;
  }
}
