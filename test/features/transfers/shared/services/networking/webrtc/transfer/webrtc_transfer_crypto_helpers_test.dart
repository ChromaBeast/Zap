@Skip(
    'webrtc_transfer_crypto_helpers.dart is a part of webrtc_manager.dart whose '
    'members are all library-private (_deriveAppLayerCryptoState, '
    '_encryptChunk/_decryptChunk, _generateCounterNonce, _chunkAadBytes, '
    '_encodeEncryptedChunkFrame, _readFramePlainSize, '
    '_decodeEncryptedChunkFrame). They are unreachable from tests without live '
    'RTCPeerConnections (flutter_webrtc platform channels), which unit tests '
    'cannot provide. The wire frame these helpers encode/decode '
    '([u32 BE plainSize][16B MAC][ct]) is identical to WebRTCChunkCipherPool\'s '
    'and is fully guarded by webrtc_chunk_cipher_pool_test.dart. Direct testing '
    'requires a lib/ refactor (public codec/crypto core), which is out of scope '
    'here.')
library;

import 'package:flutter_test/flutter_test.dart';

void main() {
  // Kept so the skip reason above stays visible in CI output until the helper
  // logic gets a public seam.
  test('WebRTC transfer crypto helpers are intentionally untested', () {
    expect(WebRTCTransferCryptoHelpersCoverage.docReason, isNotEmpty);
  });
}

/// Placeholder documenting the blocked coverage; see the library-level skip.
class WebRTCTransferCryptoHelpersCoverage {
  static const docReason =
      'Library-private part-file members; need live RTCPeerConnection to reach.';
}
