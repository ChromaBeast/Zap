part of 'lan_direct_transport_service.dart';

extension LanDirectTransportServiceSendFile on LanDirectTransportService {
  /// Sends one file: offer, decision, bytes, trailer (v2+), result.
  Future<void> _sendSingle(
    PreparedLanConnection connection,
    _LanSendJob job,
    int index,
  ) async {
    final file = job.files[index];
    final transferId = job.transferIdFor(index);
    final socket = connection.socket;
    final reader = connection._reader;
    _activeSockets[transferId] = socket;
    try {
      await _startSendCard(job, transferId, index);
      final trailerHash = connection.version >= 2;
      final checksum = trailerHash
          ? null
          : await TransferChecksum.sha256ForShareableFile(file);
      await connection.guard(_writeFrame(socket, {
        'type': 'file_offer',
        ...await _offerFields(file, transferId),
        if (trailerHash) 'hash': 'trailer' else 'sha256': checksum,
      }));
      final decision = await reader.readFrame(
          timeout: LanDirectTransportService._frameTimeout);
      final offset = await _applyDecision(job, file, transferId, decision.raw);
      if (offset == null) return;
      final sha256 = await _sendFileBytesPipelined(
        connection: connection,
        filePath: file.path!,
        fileSize: file.size,
        offset: offset,
        transferId: transferId,
        fileName: file.name,
        startedAt: DateTime.now(),
        computeHash: trailerHash,
      );
      if (trailerHash) {
        await connection.guard(
            _writeFrame(socket, {'type': 'file_trailer', 'sha256': sha256}));
      }
      final result = await reader.readFrame(
          timeout: LanDirectTransportService.resultTimeoutFor(file.size));
      await _applyResult(job, file, transferId, result.raw);
    } finally {
      _activeSockets.remove(transferId);
    }
  }

  Future<void> _startSendCard(
      _LanSendJob job, String transferId, int index) async {
    final file = job.files[index];
    TransportTransferSupport.stageContent(transferId, file.contentKind);
    _putTransfer(ActiveTransfer(
      routeLabel: 'LAN Direct',
      id: transferId,
      fileName: file.name,
      status: 'Sending over local network…',
      progress: 0,
      isDownload: false,
      phase: TransferUiPhase.preparing,
      targetLabel: job.device.name,
      batchIndex: index + 1,
      batchCount: job.files.length,
      detail: AppCopy.text('uid740be84'),
    ));
    job.started = true;
    await _notifyStart(transferId, file.name, false, 'Route: LAN socket');
  }

  Future<Map<String, Object?>> _offerFields(
      ShareableFile file, String transferId) async {
    return {
      'transferId': transferId,
      'fileName': file.name,
      'relativePath': file.normalizedRelativePath,
      if (file.contentKind != ShareContentKind.file)
        'contentKind': file.contentKind.name,
      'size': file.size,
      'resumeKey': await _resumeKeyFor(file),
    };
  }

  /// Stable across attempts at the same unchanged file, so a receiver can
  /// keep the partial from a dropped attempt and continue it. Any change to
  /// the file's size or modification time gives a new key and a fresh start.
  Future<String?> _resumeKeyFor(ShareableFile file) async {
    try {
      final stat = await File(file.path!).stat();
      return sha1
          .convert(utf8.encode('${file.path}|${file.normalizedRelativePath}|'
              '${stat.size}|${stat.modified.microsecondsSinceEpoch}'))
          .toString();
    } on FileSystemException {
      return null;
    }
  }

  /// Returns the offset to send from, or null when the receiver skipped the
  /// file. A rejection fails the card and throws.
  Future<int?> _applyDecision(_LanSendJob job, ShareableFile file,
      String transferId, Map<String, dynamic> decision) async {
    final action = decision['action'] as String?;
    if (action == 'skip') {
      await _completeSend(
        transferId: transferId,
        file: file,
        targetLabel: job.device.name,
        status: 'skipped',
        detail: decision['detail'] as String? ?? AppCopy.text('uif9663874'),
      );
      return null;
    }
    if (action != 'receive') {
      final detail = decision['detail'] as String? ??
          decision['reason'] as String? ??
          'Recipient rejected the direct LAN route.';
      await _failSend(
        transferId: transferId,
        file: file,
        targetLabel: job.device.name,
        detail: detail,
      );
      throw StateError(detail);
    }
    final offset = (decision['offset'] as num?)?.toInt() ?? 0;
    if (offset < 0 || offset > file.size) {
      throw StateError('Recipient asked for an invalid resume offset.');
    }
    return offset;
  }

  Future<void> _applyResult(_LanSendJob job, ShareableFile file,
      String transferId, Map<String, dynamic> result) async {
    final status = result['status'] as String? ?? 'failed';
    final detail = result['detail'] as String?;
    if (status == 'completed' || status == 'skipped') {
      await _completeSend(
        transferId: transferId,
        file: file,
        targetLabel: job.device.name,
        status: status,
        detail: detail ??
            (status == 'completed'
                ? AppCopy.text('ui2b5d3fd5')
                : AppCopy.text('uif9663874')),
      );
      return;
    }
    final message = detail ?? 'Recipient could not save the file.';
    await _failSend(
      transferId: transferId,
      file: file,
      targetLabel: job.device.name,
      detail: message,
    );
    throw StateError(message);
  }
}
