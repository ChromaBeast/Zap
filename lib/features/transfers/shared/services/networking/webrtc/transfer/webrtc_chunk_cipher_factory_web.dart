import 'dart:typed_data';

import '../models/webrtc_chunk_cipher.dart';

/// Web has no chunk-cipher pool or FFI; browser transfers encrypt elsewhere.
WebRTCChunkCipher createWebRTCChunkCipher({
  required Uint8List keyBytes,
  required int workerCount,
  bool allowNative = true,
  String? nativeLibraryPath,
}) {
  throw UnsupportedError('Chunk ciphers are not available on web.');
}
