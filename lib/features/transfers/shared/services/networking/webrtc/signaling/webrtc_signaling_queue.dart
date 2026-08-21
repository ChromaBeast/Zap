part of 'webrtc_signaling_service.dart';

class _QueuedCandidateBatch {
  _QueuedCandidateBatch({
    required this.targetUserId,
    required this.targetDeviceId,
    required this.senderDeviceId,
    required this.transferId,
    required this.allowBatching,
    required this.candidates,
  });

  final String targetUserId;
  final String targetDeviceId;
  final String senderDeviceId;
  final String transferId;
  final bool allowBatching;
  final List<WebRTCIceCandidateSignal> candidates;
}

extension WebRTCSignalingBatch on WebRTCSignalingService {
  Future<void> _flushCandidateBatch({
    required String targetUserId,
    required String targetDeviceId,
    required String senderDeviceId,
    required String transferId,
  }) async {
    final key = _candidateBatchKey(
      targetUserId: targetUserId,
      targetDeviceId: targetDeviceId,
      senderDeviceId: senderDeviceId,
      transferId: transferId,
    );
    final signals = _pendingCandidateSignals.remove(key);
    final allowBatching = _pendingCandidateBatchingSupport.remove(key) ?? false;
    final timer = _candidateBatchTimers.remove(key);
    timer?.cancel();
    _candidateBatchFlushCount[key] =
        (_candidateBatchFlushCount[key] ?? 0) + 1;
    if (signals == null || signals.isEmpty) return;
    final batch = _QueuedCandidateBatch(
      targetUserId: targetUserId,
      targetDeviceId: targetDeviceId,
      senderDeviceId: senderDeviceId,
      transferId: transferId,
      allowBatching: allowBatching,
      candidates: List<WebRTCIceCandidateSignal>.of(signals),
    );
    await _sendCandidateBatch(batch);
  }

  Future<void> _sendCandidateBatch(_QueuedCandidateBatch batch) async {
    Zap.log('WebRTC Signaling: Sending candidate batch'
        ' transfer=${batch.transferId}'
        ' targetUser=${batch.targetUserId}'
        ' targetDevice=${batch.targetDeviceId}'
        ' senderDevice=${batch.senderDeviceId}'
        ' allowBatching=${batch.allowBatching}'
        ' count=${batch.candidates.length}');
    final shouldSendBatch = batch.allowBatching && batch.candidates.length > 1;
    if (!shouldSendBatch) {
      for (final candidate in batch.candidates) {
        await _db
            .ref('signaling/${batch.targetUserId}/${batch.targetDeviceId}')
            .push()
            .set(
              WebRTCIceCandidateSignal(
                senderId: userId,
                senderDeviceId: batch.senderDeviceId,
                transferId: batch.transferId,
                timestamp: candidate.timestamp,
                candidate: candidate.candidate,
                sdpMid: candidate.sdpMid,
                sdpMLineIndex: candidate.sdpMLineIndex,
              ).toJson(),
            );
      }
      return;
    }
    for (var index = 0;
        index < batch.candidates.length;
        index += WebRTCSignalingService.maxCandidatesPerBatch) {
      final end = (index + WebRTCSignalingService.maxCandidatesPerBatch <
              batch.candidates.length)
          ? index + WebRTCSignalingService.maxCandidatesPerBatch
          : batch.candidates.length;
      final message = WebRTCIceCandidateBatchSignal(
        senderId: userId,
        senderDeviceId: batch.senderDeviceId,
        transferId: batch.transferId,
        timestamp: DateTime.now().millisecondsSinceEpoch,
        candidates: batch.candidates.sublist(index, end),
      ).toJson();
      await _db
          .ref('signaling/${batch.targetUserId}/${batch.targetDeviceId}')
          .push()
          .set(message);
    }
  }

  Future<void> sendOffer(
    String targetUserId,
    String targetDeviceId,
    String senderDeviceId,
    String transferId,
    WebRTCOfferSignal offerData,
  ) async {
    Zap.log('WebRTC Signaling: Sending offer'
        ' transfer=$transferId'
        ' targetUser=$targetUserId'
        ' targetDevice=$targetDeviceId'
        ' senderDevice=$senderDeviceId');
    await _db.ref('signaling/$targetUserId/$targetDeviceId').push().set({
      ...offerData.toJson(),
      'senderId': userId,
      'senderDeviceId': senderDeviceId,
      'transferId': transferId,
      'ts': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> sendAnswer(
    String targetUserId,
    String targetDeviceId,
    String senderDeviceId,
    String transferId,
    WebRTCAnswerSignal answerData,
  ) async {
    Zap.log('WebRTC Signaling: Sending answer'
        ' transfer=$transferId'
        ' targetUser=$targetUserId'
        ' targetDevice=$targetDeviceId'
        ' senderDevice=$senderDeviceId');
    await _db.ref('signaling/$targetUserId/$targetDeviceId').push().set({
      ...answerData.toJson(),
      'senderId': userId,
      'senderDeviceId': senderDeviceId,
      'transferId': transferId,
      'ts': DateTime.now().millisecondsSinceEpoch,
    });
  }
}
