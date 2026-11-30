import 'dart:typed_data';

import '../models/webrtc_chunk_cipher.dart';
import 'webrtc_chunk_cipher_pool.dart';
import 'webrtc_native_chunk_cipher.dart';

/// Returns the Rust cipher when [allowNative] is true and the bundled library
/// loads, otherwise a [WebRTCChunkCipherPool] with [workerCount] isolates.
/// Both produce identical frames, so peers may use different implementations.
WebRTCChunkCipher createWebRTCChunkCipher({
  required Uint8List keyBytes,
  required int workerCount,
  bool allowNative = true,
  String? nativeLibraryPath,
}) {
  if (allowNative) {
    final native = WebRTCNativeChunkCipher.tryCreate(
      keyBytes,
      libraryPath: nativeLibraryPath,
    );
    if (native != null) return native;
  }
  return WebRTCChunkCipherPool(keyBytes: keyBytes, workerCount: workerCount);
}
