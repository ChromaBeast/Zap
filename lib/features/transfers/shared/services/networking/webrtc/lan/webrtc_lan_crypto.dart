part of '../webrtc_manager.dart';

/// Below this the socket handshake costs more than it saves.
const int _lanUpgradeMinBytes = 4 * 1024 * 1024;

extension WebRTCLanCrypto on WebRTCManager {
  /// True when this session could carry a transfer over the LAN socket: a
  /// native friend transfer (so it is already app-layer encrypted) on a LAN
  /// route whose peer advertised the capability.
  bool _lanFastPathEligible(WebRTCTransferSession session) {
    if (kIsWeb) return false;
    if (!session.remoteTransferFeatures.contains(webRtcFeatureLanFastPath)) {
      return false;
    }
    return session.cryptoState?.cipherPool != null;
  }

  /// The socket key: HKDF over the session's transfer key, salted by the
  /// one-shot token and labelled apart from every other use of that key.
  Future<WebRTCChunkCipher> _newLanSocketCipher(
    WebRTCAppLayerCryptoState cryptoState,
    Uint8List token,
  ) async {
    final derived = await Hkdf(
      hmac: Hmac.sha256(),
      outputLength: 32,
    ).deriveKey(
      secretKey: SecretKey(cryptoState.encryptionKeyBytes),
      nonce: token,
      info: utf8.encode('webrtc-lan-fastpath-v1'),
    );
    final bytes = Uint8List.fromList(await derived.extractBytes());
    return createWebRTCChunkCipher(
      keyBytes: bytes,
      workerCount: _chunkCipherWorkerCount(),
      allowNative: nativeChunkCipherAllowed(),
    );
  }

  void _sendLanControl(
    WebRTCTransferSession session,
    Map<String, dynamic> message,
  ) {
    final channel = session.dataChannel;
    if (channel?.state != RTCDataChannelState.RTCDataChannelOpen) return;
    channel!.send(RTCDataChannelMessage(jsonEncode(message)));
  }

  void _closeLanLinks(WebRTCTransferSession session) {
    session.lanSend?.close();
    session.lanSend = null;
    session.lanRecv?.close();
    session.lanRecv = null;
    final listener = session.lanListener;
    session.lanListener = null;
    if (listener != null) unawaited(listener.close());
  }

  /// Marks a session as a LAN friend session that advertises the fast path.
  @visibleForTesting
  void debugEnableLanFastPath(String transferSessionId) {
    final session = _sessionStore.sessionFor(transferSessionId);
    if (session == null) return;
    session.connectionProfile = WebRTCConnectionProfile.lanOptimized;
    session.remoteTransferFeatures = {
      ...session.remoteTransferFeatures,
      webRtcFeatureLanFastPath,
    };
  }

  /// Kills the sender's socket as a network drop would.
  @visibleForTesting
  void debugDropLanSocket(String transferSessionId) =>
      _sessionStore.sessionFor(transferSessionId)?.lanSend?.socket.close();

  @visibleForTesting
  bool debugHasLanSocket(String transferSessionId) =>
      _sessionStore.sessionFor(transferSessionId)?.lanSend != null;
}
