part of '../webrtc_manager.dart';

extension WebRTCTransferReceiverDigest on WebRTCManager {
  /// Starts hashing the incoming bytes as they arrive, so finalization does not
  /// have to read the saved file back to verify it.
  ///
  /// Only worth doing — and only correct — when all four hold: there is a
  /// checksum to compare against (supplied now, or promised in `end` by
  /// `hashInEnd`), isolates are available, the transfer starts at byte zero (a
  /// resumed transfer's prefix is already on disk and was never hashed), and
  /// the payload is not legacy-compressed (that saved file is decompressed, so
  /// it is not the byte stream that arrives here). Every other case keeps the
  /// read-and-hash fallback.
  void _startIncomingDigest(
    WebRTCTransferSession session, {
    required String? expectedSha256,
    required int resumeOffset,
  }) {
    session.incomingDigest?.dispose();
    session.incomingDigest = null;
    final hasExpected = expectedSha256 != null && expectedSha256.isNotEmpty;
    if (kIsWeb ||
        (!hasExpected && !session.incomingHashInEnd) ||
        resumeOffset > 0 ||
        session.isCompressed) {
      return;
    }
    session.incomingDigest =
        createWebRTCIncrementalDigest(allowNative: nativeCryptoAllowed());
  }

  /// Closes the running digest and returns its hex value, or null if there was
  /// none or it failed — the caller then falls back to hashing the file.
  Future<String?> _finishIncomingDigest(WebRTCTransferSession session) async {
    final digest = session.incomingDigest;
    if (digest == null) return null;
    session.incomingDigest = null;
    try {
      return await digest.finish();
    } catch (e) {
      Zap.log(
          'WebRTC: incremental digest failed, verifying from disk instead: $e');
      return null;
    }
  }
}
