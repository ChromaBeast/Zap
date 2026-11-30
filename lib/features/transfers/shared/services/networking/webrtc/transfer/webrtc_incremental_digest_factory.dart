import 'dart:typed_data';

import 'package:zap/shared/native/native_sha256.dart';

import '../models/webrtc_incremental_digest.dart';
import 'webrtc_incremental_digest_isolate.dart';

/// Rust SHA-256 on the calling isolate when [allowNative] is true and the
/// library loads, otherwise the Dart worker-isolate digest. Same hex output.
WebRTCIncrementalDigest createWebRTCIncrementalDigest({
  bool allowNative = true,
  String? nativeLibraryPath,
}) {
  final native = allowNative
      ? NativeSha256.tryCreate(libraryPath: nativeLibraryPath)
      : null;
  if (native != null) return WebRTCNativeIncrementalDigest(native);
  return WebRTCIsolateIncrementalDigest();
}

/// Hashes each chunk synchronously as it arrives. Native SHA-256 runs at
/// gigabytes per second, so unlike the isolate digest it never falls behind
/// the link and needs no outstanding-bytes window or port copies.
class WebRTCNativeIncrementalDigest implements WebRTCIncrementalDigest {
  WebRTCNativeIncrementalDigest(this._native);

  final NativeSha256 _native;
  bool _failed = false;
  bool _done = false;

  @override
  void add(Uint8List chunk) {
    if (_failed || _done) return;
    try {
      _native.add(chunk);
    } catch (_) {
      // finish() reports null so the caller re-hashes the file from disk.
      _failed = true;
      _native.dispose();
    }
  }

  @override
  Future<String?> finish() {
    if (_failed || _done) return Future<String?>.value(null);
    _done = true;
    try {
      return Future<String?>.value(_native.close().toString());
    } catch (_) {
      return Future<String?>.value(null);
    }
  }

  @override
  void dispose() {
    _done = true;
    _native.dispose();
  }
}
