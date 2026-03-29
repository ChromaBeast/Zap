part of 'offline_nearby_service.dart';

extension OfflineNearbySend on OfflineNearbyService {
  Future<bool> sendFilesToPeer(
    OfflineNearbyPeer peer,
    List<ShareableFile> files, {
    List<String>? transferIds,
    Duration handshakeTimeout = const Duration(seconds: 4),
    bool silentFailure = false,
  }) async {
    if (files.isEmpty) return false;
    final requiresNearbyWindow = peer.isNearbyVisible;
    const expiredMessage =
        'Nearby session expired, re-open the app to reconnect.';
    if (requiresNearbyWindow && (_isNearbySessionExpired || peer.isExpired)) {
      _setAvailability(
        LocalNearbyAvailability.startupError(message: expiredMessage),
      );
      if (!silentFailure) {
        AppToast.error('Nearby session expired', detail: expiredMessage);
      }
      return false;
    }
    if (requiresNearbyWindow && !isDiscoverable.value) {
      const message = 'Open Nearby sharing and try again.';
      _setAvailability(
        LocalNearbyAvailability.startupError(message: message),
      );
      if (!silentFailure) {
        AppToast.info(
          'Nearby unavailable',
          detail: message,
        );
      }
      return false;
    }
    final requestId = 'nearby_req_${DateTime.now().microsecondsSinceEpoch}';
    final descriptors = _buildOutgoingFiles(
      files,
      transferIds,
      peer.displayName,
    );
    final session = await _createSecureSession(requestId, peer.publicKey);
    final senderUid = _auth.currentUser?.uid;
    final senderName = _auth.currentUser?.displayName ??
        _auth.currentUser?.email?.split('@').first ??
        'Nearby device';

    try {
      _rememberNearbyRecovery(peer, descriptors);
      final requestFiles = <Map<String, dynamic>>[];
      for (final desc in descriptors) {
        _updateTransfer(desc.transferId, status: 'Calculating integrity...');
        desc.sha256 = await TransferChecksum.sha256ForShareableFile(desc.file);
        requestFiles.add(
          _OfflineNearbyRequestFile(
            transferId: desc.transferId,
            fileName: desc.file.name,
            fileSize: desc.file.size,
            relativePath: desc.file.normalizedRelativePath,
            sha256: desc.sha256,
          ).toJson(),
        );
      }

      final response = await _sendNearbyRequest(
        peer,
        requestId: requestId,
        session: session,
        senderName: senderName,
        senderUid: senderUid ?? '',
        files: requestFiles,
      ).timeout(handshakeTimeout);
      final acceptedIds = response.acceptedIds;
      if (acceptedIds.isEmpty) {
        for (final desc in descriptors) {
          _updateTransfer(desc.transferId, status: 'Rejected');
          _clearNearbyRecovery([desc.transferId]);
          _scheduleTransferCleanup(desc.transferId);
        }
        AppToast.info('Nearby transfer was declined');
        return false;
      }
      final verified = await _confirmSenderVerification(peer, session)
          .timeout(handshakeTimeout);
      if (!verified) {
        for (final desc in descriptors) {
          _updateTransfer(desc.transferId, status: 'Cancelled');
          _clearNearbyRecovery([desc.transferId]);
          _scheduleTransferCleanup(desc.transferId);
        }
        return false;
      }
      await _confirmNearbySession(peer, session).timeout(handshakeTimeout);

      for (final desc in descriptors) {
        if (!acceptedIds.contains(desc.transferId)) {
          _updateTransfer(desc.transferId, status: 'Skipped by receiver');
          _clearNearbyRecovery([desc.transferId]);
          _scheduleTransferCleanup(desc.transferId);
        }
      }

      for (final desc in descriptors
          .where((item) => acceptedIds.contains(item.transferId))) {
        final nextChunkIndex =
            await _queryResumeChunkIndex(peer, session, desc.transferId);
        await _uploadToPeer(peer, session, desc, nextChunkIndex);
      }
      return true;
    } catch (e) {
      _armRetry(peer, descriptors);
      _updateNearbyRecovery(
        descriptors.map((item) => item.transferId),
        status: 'Failed (nearby)',
        detail: 'Tap Retry to continue on the same local network.',
      );
      if (!silentFailure) {
        AppToast.error('Nearby transfer failed', detail: e.toString());
      }
      return false;
    }
  }
}
