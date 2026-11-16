part of 'lan_direct_transport_service.dart';

extension LanDirectTransportServiceSendBundle on LanDirectTransportService {
  /// Sends several small files with one decision and one result round trip
  /// (protocol v3): `bundle_offer`, `bundle_decision`, the accepted files'
  /// bytes back to back, `bundle_trailer` with their digests in order, then
  /// `bundle_result`.
  Future<void> _sendBundle(
    PreparedLanConnection connection,
    _LanSendJob job,
    List<int> indexes,
  ) async {
    final socket = connection.socket;
    final reader = connection._reader;
    final ids = [for (final i in indexes) job.transferIdFor(i)];
    for (final id in ids) {
      _activeSockets[id] = socket;
    }
    try {
      for (var k = 0; k < indexes.length; k++) {
        await _startSendCard(job, ids[k], indexes[k]);
      }
      await connection.guard(_writeFrame(socket, {
        'type': 'bundle_offer',
        'files': [
          for (var k = 0; k < indexes.length; k++)
            {
              ...await _offerFields(job.files[indexes[k]], ids[k]),
              'hash': 'trailer',
            },
        ],
      }));
      final decisionFrame =
          await reader.readFrame(timeout: LanDirectTransportService._frameTimeout);
      final decisions = decisionFrame['decisions'];
      if (decisionFrame.type != 'bundle_decision' ||
          decisions is! List ||
          decisions.length != indexes.length) {
        throw StateError('Recipient sent an invalid bundle decision.');
      }

      // Every decision is applied before anything is sent, so a rejection
      // fails its card and stops the batch before bytes move.
      final receiving = <int>[];
      final offsets = <int, int>{};
      for (var k = 0; k < indexes.length; k++) {
        final offset = await _applyDecision(job, job.files[indexes[k]], ids[k],
            Map<String, dynamic>.from(decisions[k] as Map));
        if (offset != null) {
          receiving.add(k);
          offsets[k] = offset;
        }
      }

      final digests = <String?>[];
      var totalBytes = 0;
      for (final k in receiving) {
        final file = job.files[indexes[k]];
        totalBytes += file.size;
        digests.add(await _sendFileBytesPipelined(
          connection: connection,
          filePath: file.path!,
          fileSize: file.size,
          offset: offsets[k]!,
          transferId: ids[k],
          fileName: file.name,
          startedAt: DateTime.now(),
          computeHash: true,
        ));
      }
      await connection.guard(_writeFrame(
          socket, {'type': 'bundle_trailer', 'sha256': digests}));

      final resultFrame = await reader.readFrame(
          timeout: LanDirectTransportService.resultTimeoutFor(totalBytes));
      final results = resultFrame['results'];
      if (resultFrame.type != 'bundle_result' ||
          results is! List ||
          results.length != receiving.length) {
        throw StateError('Recipient sent an invalid bundle result.');
      }
      Object? firstFailure;
      for (var r = 0; r < receiving.length; r++) {
        final k = receiving[r];
        try {
          await _applyResult(job, job.files[indexes[k]], ids[k],
              Map<String, dynamic>.from(results[r] as Map));
        } catch (error) {
          firstFailure ??= error;
        }
      }
      if (firstFailure != null) throw firstFailure;
    } finally {
      for (final id in ids) {
        _activeSockets.remove(id);
      }
    }
  }
}
