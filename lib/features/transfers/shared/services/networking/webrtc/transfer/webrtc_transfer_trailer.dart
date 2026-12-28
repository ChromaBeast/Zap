part of '../webrtc_manager.dart';

/// Stands in for a trailer digest that was missing or unreadable, so the
/// comparison fails exactly like a mismatch instead of passing unverified.
const String _missingTrailerSha256 = 'missing-trailer-sha256';
final RegExp _sha256HexPattern = RegExp(r'^[0-9a-fA-F]{64}$');

/// The `end` trailer: the SHA-256 for transfers whose metadata said
/// `hashInEnd`. Only sent to peers that advertised `webRtcFeatureTrailerHash`,
/// so an older receiver still sees a bare `{type: end}`.
extension WebRTCTransferTrailer on WebRTCManager {
  /// Whether the peer on [transferSessionId] reads digests from `end`. Callers
  /// use it to skip pre-hashing work the send will not wait for.
  bool peerSupportsTrailerHash(String transferSessionId) =>
      _sessionStore
          .sessionFor(transferSessionId)
          ?.remoteTransferFeatures
          .contains(webRtcFeatureTrailerHash) ??
      false;

  @visibleForTesting
  void debugSetRemoteTransferFeatures(
    String transferSessionId,
    Set<String> features,
  ) {
    final session = _sessionStore.sessionFor(transferSessionId);
    if (session != null) session.remoteTransferFeatures = features;
  }

  /// Under app-layer encryption the trailer is sealed like the metadata, with
  /// its own context so its nonce never coincides with the metadata's.
  /// [wireBytes] is the compressed length of a streamed-gzip payload, which
  /// the receiver needs to know it has the gzip trailer before finalizing.
  Future<Map<String, dynamic>> _buildOutgoingEndMessage(
    WebRTCTransferSession session, {
    required String transferId,
    required bool hashInEnd,
    required String? sha256,
    int? wireBytes,
  }) async {
    if (!hashInEnd && wireBytes == null) return {'type': 'end'};
    final trailer = <String, dynamic>{
      if (hashInEnd && sha256 != null) 'sha256': sha256,
      if (wireBytes != null) 'wireBytes': wireBytes,
    };
    final cryptoState = session.cryptoState;
    if (cryptoState == null || cryptoState.transferId != transferId) {
      return {'type': 'end', ...trailer};
    }
    final encrypted = await _encryptJson(
      cryptoState,
      trailer,
      context: 'end:$transferId',
    );
    return {'type': 'end', 'trailer': encrypted.toMap()};
  }

  /// Records the trailer digest before finalization runs. A digest supplied up
  /// front (planned or in metadata) is kept; otherwise a missing, malformed or
  /// undecryptable trailer becomes a value that cannot match.
  Future<void> _applyIncomingEndTrailer(
    WebRTCTransferSession session,
    Map<String, dynamic> data,
  ) async {
    if (!session.incomingHashInEnd && session.incomingInflater == null) return;
    final generation = session.connectionGeneration;
    String? digest;
    try {
      final trailer = await _readIncomingTrailer(session, data);
      if (session.connectionGeneration != generation) return;
      final value = trailer['sha256'];
      if (value is String && _sha256HexPattern.hasMatch(value)) {
        digest = value.toLowerCase();
      }
      final wireBytes = trailer['wireBytes'];
      if (session.incomingInflater != null && wireBytes is int) {
        session.expectedWireBytes = wireBytes;
      }
    } catch (e) {
      Zap.log('WebRTC: unreadable end trailer: $e');
    }
    if (session.connectionGeneration != generation ||
        !session.incomingHashInEnd) {
      return;
    }
    if (digest == null) {
      _logTransferState('receive_trailer_digest_missing',
          transferId: session.incomingTransferId);
    }
    session.incomingSha256 ??= digest ?? _missingTrailerSha256;
  }

  Future<Map<String, dynamic>> _readIncomingTrailer(
    WebRTCTransferSession session,
    Map<String, dynamic> data,
  ) async {
    final cryptoState = session.cryptoState;
    final transferId = session.incomingTransferId;
    if (cryptoState == null ||
        transferId == null ||
        cryptoState.transferId != transferId) {
      return data;
    }
    // An encrypted transfer's digest must be encrypted too; a plaintext one
    // beside it is ignored.
    final sealed = data['trailer'];
    if (sealed is! Map) return const <String, dynamic>{};
    return _decryptJson(
      cryptoState,
      _encryptedPayloadFromMap(Map<String, dynamic>.from(sealed)),
      context: 'end:$transferId',
    );
  }

  void _resetIncomingStreamFeatures(WebRTCTransferSession session) {
    session.incomingHashInEnd = false;
    session.incomingInflater = null;
    session.incomingWireBytes = 0;
    session.expectedWireBytes = null;
  }
}
