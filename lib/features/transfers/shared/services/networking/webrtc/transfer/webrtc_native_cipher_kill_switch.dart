import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';

/// Remote Config boolean that turns the Rust AES-GCM chunk cipher off, so
/// transfers fall back to the Dart isolate pool without shipping a release.
/// Absent or false means native crypto is used wherever its library loads.
const String disableNativeChunkCipherKey = 'disable_native_chunk_cipher';

/// Whether the native chunk cipher may be used. Never throws: when Firebase is
/// not ready or Remote Config fails, native stays allowed, because the wire
/// format is identical and the native library still falls back by itself.
bool nativeChunkCipherAllowed({FirebaseRemoteConfig? remoteConfig}) {
  try {
    if (remoteConfig == null && Firebase.apps.isEmpty) return true;
    final config = remoteConfig ?? FirebaseRemoteConfig.instance;
    return !config.getBool(disableNativeChunkCipherKey);
  } catch (_) {
    return true;
  }
}
