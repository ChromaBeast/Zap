part of 'offline_nearby_service.dart';

/// Test-only switch that makes every streamed receive digest fail on add.
final Expando<bool> _failStreamedDigest = Expando<bool>();
final Expando<Map<String, int>> _routeHits = Expando<Map<String, int>>();
final Expando<Map<String, _DebugOutgoing>> _debugOutgoing =
    Expando<Map<String, _DebugOutgoing>>();

typedef _DebugOutgoing = ({
  OfflineNearbyPeer peer,
  _OfflineNearbySecureSession session,
  String requestId,
  _OfflineNearbyOutgoingFile desc,
});

extension OfflineNearbyStreamDebug on OfflineNearbyService {
  void _debugCountRoute(String path) {
    final hits = _routeHits[this] ??= <String, int>{};
    hits[path] = (hits[path] ?? 0) + 1;
  }

  /// Requests served per path since this service was created.
  @visibleForTesting
  Map<String, int> get debugRouteHits => _routeHits[this] ?? const {};

  @visibleForTesting
  void debugSetIdentity(SimpleKeyPair keyPair, SimplePublicKey publicKey) {
    _identityKeyPair = keyPair;
    _identityPublicKey = publicKey;
  }

  @visibleForTesting
  Future<String> debugIdentityPublicKey() => _identityPublicKeyB64();

  /// Makes this receiver answer like a v2 app (no streaming capability).
  @visibleForTesting
  void debugEmulateLegacyReceiver(bool legacy) =>
      _legacyReceiverMode[this] = legacy;

  /// Makes streamed receive digests fail, to exercise the re-read fallback.
  @visibleForTesting
  void debugFailStreamedDigest(bool fail) => _failStreamedDigest[this] = fail;

  @visibleForTesting
  Future<int> debugStartReceiver() async {
    await _ensureServer();
    return _server!.port;
  }

  /// Registers a verified, accepted incoming file as if the request,
  /// prompt and verification handshake had already completed.
  @visibleForTesting
  Future<void> debugAcceptIncoming({
    required String requestId,
    required String senderPublicKey,
    required String transferId,
    required String fileName,
    required int fileSize,
    required String destinationDirectory,
    String? sha256,
    bool deferredSha256 = true,
    bool requiresRequestMac = true,
  }) async {
    final session = await _createSecureSession(requestId, senderPublicKey);
    session.requiresRequestMac = requiresRequestMac;
    session.verified = true;
    session.receiverReady = true;
    final file = _OfflineNearbyRequestFile(
      transferId: transferId,
      fileName: fileName,
      fileSize: fileSize,
      sha256: sha256,
      deferredSha256: deferredSha256,
    );
    _secureSessions[requestId] = session;
    _acceptedRequests[requestId] = _OfflineNearbyAcceptedRequest(
      requestId: requestId,
      senderLabel: 'Sender',
      destinationDirectory: destinationDirectory,
      duplicatePolicy: DuplicateNamePolicy.rename,
      secureSession: session,
      files: {transferId: file},
    );
    _addTransfer(ActiveTransfer(
      routeLabel: 'Nearby',
      id: transferId,
      fileName: fileName,
      status: 'Waiting for sender…',
      progress: 0.0,
      isDownload: true,
      phase: TransferUiPhase.waiting,
    ));
  }

  /// Runs the post-handshake sender flow: capabilities, resume query, upload.
  /// [forceLegacy] behaves like a v2 sender talking to a v3 receiver;
  /// [deferredSha256] false sends no digest trailer, as for an up-front hash.
  @visibleForTesting
  Future<void> debugSendFile({
    required OfflineNearbyPeer peer,
    required String requestId,
    required ShareableFile file,
    required String transferId,
    bool forceLegacy = false,
    bool deferredSha256 = true,
    bool sealDigest = true,
  }) async {
    final desc =
        _buildOutgoingFiles([file], [transferId], peer.displayName).single;
    final session = await _createSecureSession(requestId, peer.publicKey);
    (_debugOutgoing[this] ??= {})[transferId] =
        (peer: peer, session: session, requestId: requestId, desc: desc);
    var capabilities = await _fetchPeerCapabilities(peer);
    capabilities = _OfflineNearbyPeerCapabilities(
      deferredSha256: capabilities.deferredSha256 && deferredSha256,
      streamUpload: capabilities.streamUpload && !forceLegacy,
      sealedDigest: capabilities.sealedDigest && sealDigest,
    );
    await _transferAcceptedFile(peer, session, desc, capabilities);
  }

  /// What the sender of [requestId] would put on its next request.
  @visibleForTesting
  Map<String, String> debugAuthHeaders(
    String requestId, {
    required String method,
    required String path,
    required String transferId,
  }) =>
      _requestAuthHeaders(_secureSessions[requestId]!,
          method: method, path: path, transferId: transferId);

  /// Posts a request the way a sender does, for receiver admission tests.
  @visibleForTesting
  Future<({Set<String> accepted, String? error, String? codeNonce})>
      debugPostRequest({
    required OfflineNearbyPeer peer,
    required String requestId,
    required Map<String, dynamic> file,
    bool withCommitment = true,
  }) async {
    final session = await _createSecureSession(requestId, peer.publicKey);
    final response = await _sendNearbyRequest(peer,
        requestId: requestId,
        session: session,
        senderName: 'Sender',
        senderUid: _auth.currentUser?.uid ?? '',
        senderDeviceId: 'sender',
        targetDeviceId: peer.deviceId,
        codeCommitment: withCommitment
            ? OfflineNearbyPairing.commitment(OfflineNearbyPairing.newNonce())
            : null,
        files: [file]);
    return (
      accepted: response.acceptedIds,
      error: response.error,
      codeNonce: response.codeNonce,
    );
  }

  @visibleForTesting
  Future<void> debugCancelOutgoing(String transferId) {
    final ctx = _debugOutgoing[this]![transferId]!;
    return _performNearbyOutgoingCancel(
        peer: ctx.peer,
        session: ctx.session,
        requestId: ctx.requestId,
        desc: ctx.desc);
  }

  @visibleForTesting
  Future<void> debugCancelIncoming(String requestId, String transferId) {
    final accepted = _acceptedRequests[requestId]!;
    return _performNearbyIncomingCancel(
        requestId: requestId,
        accepted: accepted,
        file: accepted.files[transferId]!);
  }

  @visibleForTesting
  ActiveTransfer? debugTransfer(String transferId) {
    for (final t in activeTransfers) {
      if (t.id == transferId) return t;
    }
    return null;
  }
}
