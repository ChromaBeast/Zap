part of 'lan_direct_transport_service.dart';

extension LanDirectTransportServiceRetry on LanDirectTransportService {
  /// Runs a batch and, when the connection drops after files have started,
  /// reconnects and sends only the files that have not finished. The same
  /// cards are reused, and a resumable file continues from the partial the
  /// receiver kept (see the resume key in the offer).
  ///
  /// A failure before anything started is thrown untouched so another
  /// transport can take over; a receiver's refusal or a cancel is never
  /// retried.
  Future<bool> _sendWithRetry(
    _LanSendJob job,
    PreparedLanConnection first, {
    required LanDiscoveredEndpoint? endpoint,
    required Duration connectTimeout,
  }) async {
    var pending = [for (var i = 0; i < job.files.length; i++) i];
    PreparedLanConnection? connection = first;
    for (var attempt = 0;; attempt++) {
      try {
        connection ??= await prepareDeviceConnection(
          job.device,
          endpoint: endpoint,
          connectTimeout: connectTimeout,
        );
        if (connection == null) {
          throw const SocketException('Could not reconnect to the device.');
        }
        final taken = connection;
        connection = null; // the attempt now owns it
        return await _sendAttempt(job, pending, taken,
            endpoint: endpoint, connectTimeout: connectTimeout);
      } catch (error, stack) {
        pending = _unfinishedIndices(job);
        if (job.started && pending.isEmpty && _isConnectionDrop(error)) {
          // Everything landed; only the closing handshake was lost.
          return true;
        }
        final delays = retryDelays;
        if (!job.started ||
            attempt >= delays.length ||
            !_isConnectionDrop(error) ||
            _wasCancelled(job)) {
          _failJob(job, error);
          if (job.started) throw LanDirectTransferStartedException(error);
          Error.throwWithStackTrace(error, stack);
        }
        Zap.log('LanDirectTransport: connection lost ($error); retry '
            '${attempt + 1}/${delays.length} for ${pending.length} file(s)');
        _markReconnecting(job, pending);
        await Future<void>.delayed(delays[attempt]);
        if (_wasCancelled(job)) {
          _failJob(job, error);
          throw LanDirectTransferStartedException(error);
        }
      }
    }
  }

  /// Dropped or stalled connections are worth another try; anything the
  /// receiver actually answered (rejection, failed checksum) is not.
  bool _isConnectionDrop(Object error) =>
      error is SocketException || error is TimeoutException;

  bool _wasCancelled(_LanSendJob job) => job.transferIds.any((id) =>
      _cancelledTransferIds.contains(id) ||
      _find(id)?.phase == TransferUiPhase.cancelled);

  List<int> _unfinishedIndices(_LanSendJob job) => [
        for (var i = 0; i < job.files.length; i++)
          if (_find(job.idAt(i))?.phase != TransferUiPhase.completed) i,
      ];

  void _markReconnecting(_LanSendJob job, List<int> pending) {
    for (final index in pending) {
      final card = _find(job.idAt(index));
      if (card == null || card.phase.isTerminal) continue;
      _putTransfer(card.copyWith(
        status: 'Connection lost, reconnecting…',
        phase: TransferUiPhase.waiting,
      ));
    }
  }

  /// Ends a batch for good: a started one must not leave cards stuck in a
  /// sending state.
  void _failJob(_LanSendJob job, Object error) {
    Zap.log('LanDirectTransport: sendFilesToDevice failed: $error');
    if (job.started) {
      for (final item in activeTransfers
          .where((t) => job.transferIds.contains(t.id))
          .toList()) {
        if (!item.phase.isTerminal) {
          _putTransfer(item.copyWith(
            status: 'Failed',
            phase: TransferUiPhase.failed,
            detail: AppCopy.text('ui32ab404a', [error.toString()]),
          ));
        }
      }
    }
    _cancelledTransferIds.removeAll(job.transferIds);
  }
}
