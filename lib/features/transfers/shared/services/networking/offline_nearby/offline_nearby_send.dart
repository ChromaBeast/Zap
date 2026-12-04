part of 'offline_nearby_service.dart';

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
    final requestId = 'nearby_req_${DateTime.now().microsecondsSinceEpoch}';
    final descriptors = _buildOutgoingFiles(
      files,
      transferIds,
      peer.displayName,
    );
    final session = await _createSecureSession(
      requestId,
      peer.publicKey,
      friendSecret: friendMode ? base64Url.decode(friendSecret) : null,
    );
    final senderUid = _auth.currentUser?.uid;
    final senderName = _auth.currentUser?.displayName ??
        _auth.currentUser?.email?.split('@').first ??
        'Nearby device';

    final attempt = NearbySendAttempt();
    var awaitingReceiver = false;
    final settledIds = <String>{};
    // Friend share and remote batch pass their own card ids and keep their
    // own recovery job and Retry; a nearby copy would resend the batch.
    final callerOwned = friendMode && transferIds != null;
    final batchIds = descriptors.map((item) => item.transferId).toList();
    if (callerOwned) _callerOwnedRecoveryIds.addAll(batchIds);
    try {
      _rememberNearbyRecovery(peer, descriptors);
      final capabilities = await _fetchPeerCapabilities(peer);
      if (!friendMode && !capabilities.codeCommit) {
        // Its codes could be ground, so it is never offered a file.
        throw StateError('The receiver needs a newer Zap for nearby sharing');
      }
      final deferredSha256 = capabilities.deferredSha256;
      final requestFiles = <Map<String, dynamic>>[];
      for (final desc in descriptors) {
        if (!deferredSha256) {
          _updateTransfer(desc.transferId, status: 'Calculating integrity…');
          desc.sha256 =
              await TransferChecksum.sha256ForShareableFile(desc.file);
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

      awaitingReceiver = true;
      final response = await _sendNearbyRequest(
        peer,
        requestId: requestId,
        session: session,
        senderName: senderName,
        senderUid: senderUid ?? '',
        senderDeviceId: _deviceService.currentDeviceId ?? '',
        targetDeviceId: peer.deviceId,
        friendSessionId: friendSessionId,
        codeCommitment: friendMode
            ? null
            : OfflineNearbyPairing.commitment(
                session.senderNonce = OfflineNearbyPairing.newNonce()),
        files: requestFiles,
      ).timeout(handshakeTimeout);
      final acceptedIds = response.acceptedIds;
      final refusal = response.error;
      if (acceptedIds.isEmpty && refusal != null) {
        // Refused before its user was asked, so nothing reached them and
        // another transport may still deliver the batch.
        Zap.log('OfflineNearby: receiver refused request ($refusal)');
        for (final desc in descriptors) {
          _updateTransfer(desc.transferId,
              status: 'Failed (nearby)', detail: 'Receiver refused: $refusal');
          _clearNearbyRecovery([desc.transferId]);
          _scheduleTransferCleanup(desc.transferId);
        }
        if (!silentFailure) {
          AppToast.error(AppCopy.text('ui55c5943a'),
              detail: 'Receiver refused: $refusal');
        }
        return NearbySendResult(NearbySendStatus.safeFailure,
            detail: 'Receiver refused: $refusal');
      }
      if (acceptedIds.isEmpty) {
        for (final desc in descriptors) {
          _updateTransfer(desc.transferId, status: 'Rejected');
          _clearNearbyRecovery([desc.transferId]);
          _scheduleTransferCleanup(desc.transferId);
        }
        AppToast.info(AppCopy.text('ui7dd1497a'));
        return const NearbySendResult(NearbySendStatus.rejected);
      }
      attempt.receiverAccepted();
      if (deferredSha256 &&
          (!response.deferredSha256 ||
              response.deferredSha256Proof != _confirmProof(session))) {
        throw StateError(
            'Receiver does not support deferred integrity verification');
      }

      for (final desc in descriptors
          .where((item) => acceptedIds.contains(item.transferId))) {
        _setTransferActions(
          desc.transferId,
          primaryLabel: AppCopy.text('ui35afca3b'),
          primaryKind: TransferActionKind.cancel,
          primaryAction: () {
            unawaited(_cancelNearbyOutgoingTransfer(
              peer: peer,
              session: session,
              requestId: requestId,
              desc: desc,
            ));
          },
        );
      }

      if (!friendMode) {
        await _revealPairingNonce(peer, session, response.codeNonce)
            .timeout(handshakeTimeout);
      }
      final verified = await (friendMode
              ? Future<bool>.value(true)
              : _confirmSenderVerification(peer, session))
          .timeout(handshakeTimeout);
      if (!verified) {
        for (final desc in descriptors) {
          _updateTransfer(desc.transferId, status: 'Cancelled');
          _clearNearbyRecovery([desc.transferId]);
          _scheduleTransferCleanup(desc.transferId);
        }
        return const NearbySendResult(NearbySendStatus.cancelled);
      }
      await _confirmNearbySession(peer, session).timeout(handshakeTimeout);

      for (final desc in descriptors) {
        if (!acceptedIds.contains(desc.transferId)) {
          settledIds.add(desc.transferId);
          _updateTransfer(desc.transferId, status: 'Skipped by receiver');
          _clearNearbyRecovery([desc.transferId]);
          _scheduleTransferCleanup(desc.transferId);
        }
      }

      for (final desc in descriptors
          .where((item) => acceptedIds.contains(item.transferId))) {
        if (_isNearbyTransferCancelled(desc.transferId)) {
          attempt.cancelled();
          settledIds.add(desc.transferId);
          continue;
        }
        try {
          attempt.payloadAttempted();
          onTransferStarted?.call();
          await _transferAcceptedFile(peer, session, desc, capabilities);
          attempt.fileCompleted(desc.transferId);
          settledIds.add(desc.transferId);
        } on _OfflineNearbyTransferCancelledException catch (e) {
          attempt.cancelled();
          settledIds.add(desc.transferId);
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
            userOrDeviceName: peer.displayName,
            isSender: true,
            filePath: desc.file.path,
          );
          _scheduleTransferCleanup(desc.transferId);
          continue;
        }
      }
      return attempt.completed;
    } catch (e) {
      if (e is _OfflineNearbyTransferCancelledException) {
        return const NearbySendResult(NearbySendStatus.cancelled);
      }
      final pending = descriptors
          .where((item) =>
              !settledIds.contains(item.transferId) &&
              !_isNearbyTransferCancelled(item.transferId))
          .toList();
      final result = attempt.failure(e,
          uncertainRequest: awaitingReceiver && !isNearbyConnectionFailure(e));
      if (callerOwned || (silentFailure && !result.terminalFailure)) {
        // The caller retries or reroutes this batch; a Retry card or
        // recovery job here would let the user deliver it a second time.
        _dropNearbyRecoveryJob(batchIds);
        batchIds.forEach(_dismissTransfer);
        return result;
      }
      _armRetry(peer, pending);
      _updateNearbyRecovery(
        pending.map((item) => item.transferId),
        status: 'Failed (nearby)',
        detail: AppCopy.text('ui1a22b397'),
      );
      if (!silentFailure) {
        ErrorFeedbackMapper.showToast(
          e,
          fallbackTitle: AppCopy.text('ui55c5943a'),
          fallbackDetail: AppCopy.text('uiebb598e8'),
        );
      }
      return result;
    } finally {
      if (callerOwned) _callerOwnedRecoveryIds.removeAll(batchIds);
    }
  }
}
