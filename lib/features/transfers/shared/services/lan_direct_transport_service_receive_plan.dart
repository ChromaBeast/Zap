part of 'lan_direct_transport_service.dart';

/// What the receiver decided about one offered file, and the state of its
/// receive from there on.
class _IncomingPlan {
  _IncomingPlan({
    required this.transferId,
    required this.fileName,
    required this.size,
    required this.senderLabel,
    required this.trailerHash,
    this.expectedSha256,
  });

  final String transferId;
  final String fileName;
  final int size;
  final String senderLabel;
  final bool trailerHash;
  String? expectedSha256;
  String? actualSha256;

  /// `receive`, `skip` or `reject`.
  String action = 'receive';
  String? reason;
  String? detail;
  _ResolvedIncoming? resolved;
  int offset = 0;

  /// The temp file is keyed by the sender's file identity, so a failed
  /// attempt leaves a partial the next attempt can continue.
  bool resumable = false;

  /// The card has already been ended (failed or cancelled).
  bool ended = false;

  Map<String, Object?> get decision => {
        'action': action,
        if (action == 'receive') 'offset': offset,
        if (reason != null) 'reason': reason,
        if (detail != null) 'detail': detail,
      };
}

final _resumeKeyPattern = RegExp(r'^[0-9a-f]{16,64}$');

extension LanDirectTransportServiceReceivePlan on LanDirectTransportService {
  /// Decides on one offer. For `receive` it also creates the card and posts
  /// the start notification; nothing is written to the socket.
  Future<_IncomingPlan> _planIncoming(
    Map<String, dynamic> offer, {
    required String transferId,
    required String senderLabel,
    required String? senderDeviceId,
  }) async {
    final size = (offer['size'] as num?)?.toInt() ??
        (offer['fileSize'] as num?)?.toInt() ??
        0;
    final plan = _IncomingPlan(
      transferId: transferId,
      fileName: TransferStringUtils.sanitizeFilename(
          offer['fileName'] as String? ??
              offer['name'] as String? ??
              'Incoming file'),
      size: size,
      senderLabel: senderLabel,
      // v2+ senders hash while sending and deliver the digest after the bytes.
      trailerHash: offer['hash'] == 'trailer',
      expectedSha256: offer['sha256'] as String?,
    );
    if (size <= 65536) {
      TransportTransferSupport.stageContent(transferId, offer['contentKind']);
    }
    final prefs = Zap.find<ReceivePreferencesService>();
    final destination = await prefs.initialDirectory();
    final storage = await Zap.find<StorageHealthService>()
        .checkIncomingCapacity(directoryPath: destination, bytesNeeded: size);
    if (!storage.writable || !storage.enoughSpace) {
      return plan
        ..action = 'reject'
        ..reason = 'REJECT_NO_SPACE'
        ..detail = 'Insufficient storage capacity.';
    }
    final resumeKey = offer['resumeKey'];
    final resumable =
        resumeKey is String && _resumeKeyPattern.hasMatch(resumeKey);
    final resolved = await _resolveIncomingPaths(
      destinationDirectory: destination,
      tempKey:
          resumable ? 'r_${senderDeviceId ?? 'peer'}_$resumeKey' : transferId,
      fileName: plan.fileName,
      relativePath: offer['relativePath'] as String?,
      duplicatePolicy: prefs.duplicatePolicy,
    );
    plan.resolved = resolved;
    if (resolved.skip) {
      return plan
        ..action = 'skip'
        ..detail = 'Skipped because the file already exists.';
    }
    plan.resumable = resumable;
    if (resumable) {
      await _settlePartialWriter(resolved.tempPath);
      plan.offset = await _partialOffset(resolved.tempPath, size);
    }

    _putTransfer(
      ActiveTransfer(
        routeLabel: 'LAN Direct',
        id: transferId,
        fileName: plan.fileName,
        status: 'Receiving over local network…',
        progress: size > 0 ? plan.offset / size : 0,
        isDownload: true,
        phase: TransferUiPhase.transferring,
        detail: AppCopy.text('uid740be84'),
      ),
    );
    await _notifyStart(transferId, plan.fileName, true, 'Route: LAN socket');
    return plan;
  }

  /// Bytes already on disk from an earlier attempt, or 0. A partial that is
  /// not shorter than the file cannot be continued and is removed.
  Future<int> _partialOffset(String tempPath, int size) async {
    final partial = File(tempPath);
    try {
      if (!await partial.exists()) return 0;
      final length = await partial.length();
      if (length > 0 && length < size) return length;
      await partial.delete();
    } on FileSystemException catch (error) {
      Zap.log('LanDirectTransport: partial check failed (${error.osError})');
    }
    return 0;
  }

  /// Ends [plan]'s card as failed (or cancelled, after a local cancel). The
  /// partial is kept only when it is resumable and the user did not cancel.
  Future<void> _abandonIncoming(_IncomingPlan plan, Object error,
      {bool keepPartial = true}) async {
    if (plan.ended) return;
    plan.ended = true;
    final cancelled = _cancelledTransferIds.contains(plan.transferId);
    final resolved = plan.resolved;
    if (resolved != null && (!keepPartial || !plan.resumable || cancelled)) {
      await _discardPartial(File(resolved.tempPath));
    }
    await _failReceive(
      transferId: plan.transferId,
      fileName: plan.fileName,
      fileSize: plan.size,
      detail: error.toString(),
      senderLabel: plan.senderLabel,
    );
  }
}
