part of 'offline_nearby_service.dart';

/// The state of one `sendFilesToPeerWithResult` call, shared by its stages.
class _NearbySendRun {
  _NearbySendRun({
    required this.peer,
    required this.requestId,
    required this.session,
    required this.descriptors,
    required this.friendMode,
    required this.silentFailure,
    required this.handshakeTimeout,
    required this.callerOwned,
  }) : batchIds = descriptors.map((item) => item.transferId).toList();

  final OfflineNearbyPeer peer;
  final String requestId;
  final _OfflineNearbySecureSession session;
  final List<_OfflineNearbyOutgoingFile> descriptors;
  final bool friendMode;
  final bool silentFailure;
  final Duration handshakeTimeout;

  /// Friend share and remote batch pass their own card ids and keep their
  /// own recovery job and Retry; a nearby copy would resend the batch.
  final bool callerOwned;
  final List<String> batchIds;

  final NearbySendAttempt attempt = NearbySendAttempt();
  final Set<String> settledIds = <String>{};
  bool awaitingReceiver = false;
  Set<String> acceptedIds = const <String>{};

  Iterable<_OfflineNearbyOutgoingFile> get accepted =>
      descriptors.where((item) => acceptedIds.contains(item.transferId));
}

extension OfflineNearbySend on OfflineNearbyService {
  Future<NearbySendResult> sendFilesToPeerWithResult(
    OfflineNearbyPeer peer,
    List<ShareableFile> files, {
    List<String>? transferIds,
    Duration handshakeTimeout = const Duration(seconds: 4),
    bool silentFailure = false,
    String? friendSessionId,
    String? friendSecret,
    void Function()? onTransferStarted,
  }) async {
    if (files.isEmpty) {
      return const NearbySendResult(NearbySendStatus.safeFailure);
    }
    final friendMode = friendSessionId != null && friendSecret != null;
    if ((friendSessionId == null) != (friendSecret == null)) {
      return const NearbySendResult(NearbySendStatus.safeFailure);
    }
    final blocked = _nearbySendBlocker(
      peer,
      friendMode: friendMode,
      silentFailure: silentFailure,
    );
    if (blocked != null) return blocked;
    final requestId = 'nearby_req_${DateTime.now().microsecondsSinceEpoch}';
    final _OfflineNearbySecureSession session;
    try {
      session = await _createSecureSession(
        requestId,
        peer.publicKey,
        friendSecret: friendMode ? base64Url.decode(friendSecret) : null,
      );
    } on _OfflineNearbySecurityException catch (error) {
      // Nothing was sent, so another transport may still take the batch.
      Zap.log('OfflineNearby: peer key refused (${error.errorCode})');
      if (!silentFailure) AppToast.error(AppCopy.text('ui55c5943a'));
      return const NearbySendResult(NearbySendStatus.safeFailure);
    }
    final descriptors = _buildOutgoingFiles(
      files,
      transferIds,
      peer.displayName,
    );
    final senderUid = _auth.currentUser?.uid;
    final senderName = _auth.currentUser?.displayName ??
        _auth.currentUser?.email?.split('@').first ??
        'Nearby device';

    final run = _NearbySendRun(
      peer: peer,
      requestId: requestId,
      session: session,
      descriptors: descriptors,
      friendMode: friendMode,
      silentFailure: silentFailure,
      handshakeTimeout: handshakeTimeout,
      callerOwned: friendMode && transferIds != null,
    );
    if (run.callerOwned) _callerOwnedRecoveryIds.addAll(run.batchIds);
    try {
      return await _executeNearbySend(
        run,
        senderName: senderName,
        senderUid: senderUid,
        friendSessionId: friendSessionId,
        onTransferStarted: onTransferStarted,
      );
    } catch (e) {
      return _nearbySendFailure(run, e);
    } finally {
      if (run.callerOwned) _callerOwnedRecoveryIds.removeAll(run.batchIds);
    }
  }

  Future<_OfflineNearbyRequestResponse> _requestNearbyAcceptance(
    _NearbySendRun run,
    List<Map<String, dynamic>> requestFiles, {
    required String senderName,
    required String? senderUid,
    required String? friendSessionId,
  }) {
    run.awaitingReceiver = true;
    return _sendNearbyRequest(
      run.peer,
      requestId: run.requestId,
      session: run.session,
      senderName: senderName,
      senderUid: senderUid ?? '',
      senderDeviceId: _deviceService.currentDeviceId ?? '',
      targetDeviceId: run.peer.deviceId,
      friendSessionId: friendSessionId,
      codeCommitment: run.friendMode
          ? null
          : OfflineNearbyPairing.commitment(
              run.session.senderNonce = OfflineNearbyPairing.newNonce()),
      files: requestFiles,
    ).timeout(run.handshakeTimeout);
  }

  Future<NearbySendResult> _executeNearbySend(
    _NearbySendRun run, {
    required String senderName,
    required String? senderUid,
    required String? friendSessionId,
    required void Function()? onTransferStarted,
  }) async {
    _rememberNearbyRecovery(run.peer, run.descriptors);
    final capabilities = await _fetchPeerCapabilities(run.peer);
    if (!run.friendMode && !capabilities.codeCommit) {
      // Its codes could be ground, so it is never offered a file.
      throw StateError('The receiver needs a newer Zap for nearby sharing');
    }
    final deferredSha256 = capabilities.deferredSha256;
    final requestFiles = await _buildNearbyRequestFiles(
      run.descriptors,
      deferredSha256: deferredSha256,
      // The peer's key is unproven until the codes are compared, and it alone
      // decides [deferredSha256], so it is never sent a hash up front.
      // Every chunk is authenticated either way.
      hashUpFront: !deferredSha256 && run.friendMode,
    );

    final response = await _requestNearbyAcceptance(
      run,
      requestFiles,
      senderName: senderName,
      senderUid: senderUid,
      friendSessionId: friendSessionId,
    );
    final early = _applyNearbyResponse(
      run,
      response,
      deferredSha256: deferredSha256,
    );
    if (early != null) return early;

    final cancelled = await _completeNearbyHandshake(run, response);
    if (cancelled != null) return cancelled;

    _settleSkippedNearbyFiles(run);
    await _sendAcceptedNearbyFiles(run, capabilities, onTransferStarted);
    return run.attempt.completed;
  }

  /// A failure result when the peer cannot be sent to right now, else null.
  NearbySendResult? _nearbySendBlocker(
    OfflineNearbyPeer peer, {
    required bool friendMode,
    required bool silentFailure,
  }) {
    final requiresNearbyWindow = peer.isNearbyVisible && !friendMode;
    const expiredMessage =
        'Nearby session expired, re-open the app to reconnect.';
    if (requiresNearbyWindow && (_isNearbySessionExpired || peer.isExpired)) {
      _setAvailability(
        LocalNearbyAvailability.startupError(message: expiredMessage),
      );
      if (!silentFailure) {
        AppToast.error(AppCopy.text('uiaef49b77'), detail: expiredMessage);
      }
      return const NearbySendResult(NearbySendStatus.safeFailure);
    }
    if (requiresNearbyWindow && !isDiscoverable.value) {
      final message = AppCopy.text('ui1172895a');
      _setAvailability(
        LocalNearbyAvailability.startupError(message: message),
      );
      if (!silentFailure) {
        AppToast.info(
          AppCopy.text('uibff05de0'),
          detail: message,
        );
      }
      return const NearbySendResult(NearbySendStatus.safeFailure);
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> _buildNearbyRequestFiles(
    List<_OfflineNearbyOutgoingFile> descriptors, {
    required bool deferredSha256,
    required bool hashUpFront,
  }) async {
    final requestFiles = <Map<String, dynamic>>[];
    for (final desc in descriptors) {
      if (hashUpFront) {
        _updateTransfer(desc.transferId, status: 'Calculating integrity…');
        desc.sha256 = await TransferChecksum.sha256ForShareableFile(desc.file);
      }
      requestFiles.add(
        _OfflineNearbyRequestFile(
          contentKind: desc.file.contentKind,
          transferId: desc.transferId,
          fileName: desc.file.name,
          fileSize: desc.file.size,
          relativePath: desc.file.normalizedRelativePath,
          sha256: desc.sha256,
          deferredSha256: deferredSha256,
        ).toJson(),
      );
    }
    return requestFiles;
  }

  /// Records what the receiver accepted. Returns the final result when it
  /// refused or rejected everything, else null.
  NearbySendResult? _applyNearbyResponse(
    _NearbySendRun run,
    _OfflineNearbyRequestResponse response, {
    required bool deferredSha256,
  }) {
    final acceptedIds = response.acceptedIds;
    run.acceptedIds = acceptedIds;
    final refusal = response.error;
    if (acceptedIds.isEmpty && refusal != null) {
      // Refused before its user was asked, so nothing reached them and
      // another transport may still deliver the batch.
      Zap.log('OfflineNearby: receiver refused request ($refusal)');
      for (final desc in run.descriptors) {
        _updateTransfer(desc.transferId,
            status: 'Failed (nearby)', detail: 'Receiver refused: $refusal');
        _clearNearbyRecovery([desc.transferId]);
        _scheduleTransferCleanup(desc.transferId);
      }
      if (!run.silentFailure) {
        AppToast.error(AppCopy.text('ui55c5943a'),
            detail: 'Receiver refused: $refusal');
      }
      return NearbySendResult(NearbySendStatus.safeFailure,
          detail: 'Receiver refused: $refusal');
    }
    if (acceptedIds.isEmpty) {
      for (final desc in run.descriptors) {
        _updateTransfer(desc.transferId, status: 'Rejected');
        _clearNearbyRecovery([desc.transferId]);
        _scheduleTransferCleanup(desc.transferId);
      }
      AppToast.info(AppCopy.text('ui7dd1497a'));
      return const NearbySendResult(NearbySendStatus.rejected);
    }
    run.attempt.receiverAccepted();
    if (deferredSha256 &&
        (!response.deferredSha256 ||
            response.deferredSha256Proof != _confirmProof(run.session))) {
      throw StateError(
          'Receiver does not support deferred integrity verification');
    }
    return null;
  }

  /// Offers Cancel on each accepted file, then pairs and confirms the
  /// session. Returns a cancelled result when the code check fails.
  Future<NearbySendResult?> _completeNearbyHandshake(
    _NearbySendRun run,
    _OfflineNearbyRequestResponse response,
  ) async {
    final peer = run.peer;
    final session = run.session;
    for (final desc in run.accepted) {
      _setTransferActions(
        desc.transferId,
        primaryLabel: AppCopy.text('ui35afca3b'),
        primaryKind: TransferActionKind.cancel,
        primaryAction: () {
          unawaited(_cancelNearbyOutgoingTransfer(
            peer: peer,
            session: session,
            requestId: run.requestId,
            desc: desc,
          ));
        },
      );
    }

    if (!run.friendMode) {
      await _revealPairingNonce(peer, session, response.codeNonce)
          .timeout(run.handshakeTimeout);
    }
    final verified = await (run.friendMode
            ? Future<bool>.value(true)
            : _confirmSenderVerification(peer, session))
        .timeout(run.handshakeTimeout);
    if (!verified) {
      for (final desc in run.descriptors) {
        _updateTransfer(desc.transferId, status: 'Cancelled');
        _clearNearbyRecovery([desc.transferId]);
        _scheduleTransferCleanup(desc.transferId);
      }
      return const NearbySendResult(NearbySendStatus.cancelled);
    }
    await _confirmNearbySession(peer, session).timeout(run.handshakeTimeout);
    return null;
  }

  void _settleSkippedNearbyFiles(_NearbySendRun run) {
    for (final desc in run.descriptors) {
      if (!run.acceptedIds.contains(desc.transferId)) {
        run.settledIds.add(desc.transferId);
        _updateTransfer(desc.transferId, status: 'Skipped by receiver');
        _clearNearbyRecovery([desc.transferId]);
        _scheduleTransferCleanup(desc.transferId);
      }
    }
  }

  Future<void> _sendAcceptedNearbyFiles(
    _NearbySendRun run,
    _OfflineNearbyPeerCapabilities capabilities,
    void Function()? onTransferStarted,
  ) async {
    for (final desc in run.accepted) {
      if (_isNearbyTransferCancelled(desc.transferId)) {
        run.attempt.cancelled();
        run.settledIds.add(desc.transferId);
        continue;
      }
      try {
        run.attempt.payloadAttempted();
        onTransferStarted?.call();
        await _transferAcceptedFile(run.peer, run.session, desc, capabilities);
        run.attempt.fileCompleted(desc.transferId);
        run.settledIds.add(desc.transferId);
      } on _OfflineNearbyTransferCancelledException catch (e) {
        run.attempt.cancelled();
        run.settledIds.add(desc.transferId);
        final cancelDetail = e.actor == 'receiver'
            ? 'Cancelled by receiver.'
            : 'Cancelled by you.';
        _markNearbyTransferCancelled(desc.transferId);
        _markNearbyTransferUiCancelled(
          desc.transferId,
          detail: cancelDetail,
        );
        _clearNearbyRecovery([desc.transferId]);
        await _logNearbyCancellationOnce(
          transferId: desc.transferId,
          fileName: desc.file.name,
          fileSize: desc.file.size,
          userOrDeviceName: run.peer.displayName,
          isSender: true,
          filePath: desc.file.path,
        );
        _scheduleTransferCleanup(desc.transferId);
        continue;
      }
    }
  }

  NearbySendResult _nearbySendFailure(_NearbySendRun run, Object e) {
    if (e is _OfflineNearbyTransferCancelledException) {
      return const NearbySendResult(NearbySendStatus.cancelled);
    }
    final pending = run.descriptors
        .where((item) =>
            !run.settledIds.contains(item.transferId) &&
            !_isNearbyTransferCancelled(item.transferId))
        .toList();
    final result = run.attempt.failure(e,
        uncertainRequest:
            run.awaitingReceiver && !isNearbyConnectionFailure(e));
    if (run.callerOwned || (run.silentFailure && !result.terminalFailure)) {
      // The caller retries or reroutes this batch; a Retry card or
      // recovery job here would let the user deliver it a second time.
      _dropNearbyRecoveryJob(run.batchIds);
      run.batchIds.forEach(_dismissTransfer);
      return result;
    }
    _armRetry(run.peer, pending);
    _updateNearbyRecovery(
      pending.map((item) => item.transferId),
      status: 'Failed (nearby)',
      detail: AppCopy.text('ui1a22b397'),
    );
    if (!run.silentFailure) {
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: AppCopy.text('ui55c5943a'),
        fallbackDetail: AppCopy.text('uiebb598e8'),
      );
    }
    return result;
  }
}
