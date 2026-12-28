part of 'lan_direct_transport_service.dart';

extension LanDirectTransportServiceReceiveBundle on LanDirectTransportService {
  Future<void> _receiveSingle(
    Socket socket,
    _SocketReader reader,
    LanSocketFrame frame, {
    String? senderDeviceId,
  }) async {
    final transferId = frame.transferId ?? const Uuid().v4();
    _activeSockets[transferId] = socket;
    try {
      final plan = await _planIncoming(
        frame.raw,
        transferId: transferId,
        senderLabel: senderDeviceId ?? 'My Device',
        senderDeviceId: senderDeviceId,
      );
      await _writeFrame(socket, plan.decision);
      if (plan.action == 'skip') {
        await _completeIncoming(plan, plan.resolved!.finalPath,
            status: 'skipped');
      }
      if (plan.action != 'receive') return;
      await _receiveBody(reader, plan, readTrailer: plan.trailerHash);
      final savedPath = await _verifyIncoming(plan, socket);
      // Acknowledge before history, notifications and auto-open so slow
      // post-processing cannot push the sender past its result timeout.
      await _writeFrame(socket, _resultFrame(plan, savedPath));
      if (savedPath != null) {
        await _completeIncoming(plan, savedPath, status: 'completed');
      }
    } finally {
      _activeSockets.remove(transferId);
    }
  }

  /// Protocol v3: several small files with one decision and one result frame.
  Future<void> _receiveBundle(
    Socket socket,
    _SocketReader reader,
    LanSocketFrame frame, {
    String? senderDeviceId,
  }) async {
    final offers = frame['files'];
    if (offers is! List ||
        offers.isEmpty ||
        offers.length > LanDirectTransportService._maxBundleOffer) {
      throw const FormatException('Invalid LAN bundle offer.');
    }
    final plans = <_IncomingPlan>[];
    try {
      for (final offer in offers) {
        final map = Map<String, dynamic>.from(offer as Map);
        final transferId = map['transferId'] as String? ?? const Uuid().v4();
        _activeSockets[transferId] = socket;
        plans.add(await _planIncoming(
          map,
          transferId: transferId,
          senderLabel: senderDeviceId ?? 'My Device',
          senderDeviceId: senderDeviceId,
        ));
      }
      await _writeFrame(socket, {
        'type': 'bundle_decision',
        'decisions': [for (final plan in plans) plan.decision],
      });
      final receiving = [
        for (final plan in plans)
          if (plan.action == 'receive') plan,
      ];
      await _receiveBundleBodies(reader, receiving);

      final saved = <_IncomingPlan, String?>{};
      for (final plan in receiving) {
        saved[plan] = await _verifyIncoming(plan, socket);
      }
      await _writeFrame(socket, {
        'type': 'bundle_result',
        'results': [
          for (final plan in receiving) _resultFrame(plan, saved[plan]),
        ],
      });
      for (final plan in plans) {
        if (plan.action == 'skip') {
          await _completeIncoming(plan, plan.resolved!.finalPath,
              status: 'skipped');
        } else if (saved[plan] != null) {
          await _completeIncoming(plan, saved[plan]!, status: 'completed');
        }
      }
    } finally {
      for (final plan in plans) {
        _activeSockets.remove(plan.transferId);
      }
    }
  }

  /// Reads every body and the shared trailer; a failure abandons all of them.
  Future<void> _receiveBundleBodies(
    _SocketReader reader,
    List<_IncomingPlan> receiving,
  ) async {
    try {
      for (final plan in receiving) {
        await _receiveBody(reader, plan, readTrailer: false);
      }
      final totalBytes = receiving.fold<int>(0, (sum, p) => sum + p.size);
      final trailer = await reader.readFrame(
        timeout: LanDirectTransportService.resultTimeoutFor(totalBytes),
      );
      final digests = trailer['sha256'];
      final valid = trailer.type == 'bundle_trailer' &&
          digests is List &&
          digests.length == receiving.length;
      for (var i = 0; i < receiving.length; i++) {
        _takeTrailerDigest(receiving[i], valid, valid ? digests[i] : null);
      }
    } catch (error) {
      // Files received before the failure, and those never reached, end
      // with it; resumable partials stay for the next attempt.
      for (final plan in receiving) {
        await _abandonIncoming(plan, error);
      }
      rethrow;
    }
  }

  Map<String, Object?> _resultFrame(_IncomingPlan plan, String? savedPath) =>
      savedPath == null
          ? {'status': 'failed', 'detail': plan.detail}
          : {'status': 'completed', 'detail': 'Saved on this device over LAN.'};
}
