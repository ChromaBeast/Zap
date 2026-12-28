part of 'nearby_native_transport_service.dart';

/// What the user answered to an accept prompt.
typedef _NearbyAnswer = ({
  Set<String> acceptedIds,
  _AcceptedIncomingNearbyTransfer saveTo,
});

extension NearbyNativeTransportServiceIncomingAccept
    on NearbyNativeTransportService {
  /// Answers the accept prompt in tests, in place of the dialog. [code] is
  /// the link's code, or null for a sender that shows none.
  @visibleForTesting
  static Future<TransferAcceptDecision?> Function(
      List<TransferAcceptFileOption> files, String? code)? debugAcceptPrompt;

  void _markAccepted(
      _IncomingNearbyMeta meta, _AcceptedIncomingNearbyTransfer accepted) {
    meta.accepted = accepted;
    if (meta.size <= 65536) {
      TransportTransferSupport.stageContent(meta.transferId, meta.contentKind);
    }
    unawaited(_tryFinalizeIncoming(meta.payloadId));
  }

  /// Asks about a file that no approved offer covers, together with others
  /// that arrive in the same moment. Each file is asked about once; saying
  /// yes to some never covers later ones.
  void _queueForPrompt(_IncomingNearbyMeta meta) {
    final endpointId = meta.endpointId;
    final waiting = _offers.unprompted.putIfAbsent(endpointId, () => []);
    if (waiting.length >= _IncomingNearbyOffer.maxFiles) {
      unawaited(_refuseIncoming(meta));
      return;
    }
    waiting.add(meta);
    _schedulePrompt(endpointId);
  }

  void _schedulePrompt(String endpointId) {
    if (_offers.openPrompts.containsKey(endpointId)) return;
    _offers.promptTimers.putIfAbsent(
      endpointId,
      () => Timer(
          _timings.promptGather, () => unawaited(_promptWaiting(endpointId))),
    );
  }

  Future<void> _promptWaiting(String endpointId) async {
    _offers.promptTimers.remove(endpointId);
    final metas = [
      for (final meta in _offers.unprompted.remove(endpointId) ??
          const <_IncomingNearbyMeta>[])
        if (_isCurrent(meta)) meta,
    ];
    if (metas.isEmpty) return;
    final prompt = _NearbyPrompt()
      ..payloadIds.addAll(metas.map((meta) => meta.payloadId));
    _offers.openPrompts[endpointId] = prompt;
    final answer = await _askToReceive(
      endpointId,
      {for (final meta in metas) meta.transferId: meta.announced},
      prompt: prompt,
    );
    _offers.openPrompts.remove(endpointId);
    for (final meta in metas) {
      if (!_isCurrent(meta)) continue;
      if (answer != null && answer.acceptedIds.contains(meta.transferId)) {
        _markAccepted(meta, answer.saveTo);
      } else {
        await _refuseIncoming(meta);
      }
    }
    if (_offers.unprompted.containsKey(endpointId)) {
      _schedulePrompt(endpointId);
    }
  }

  bool _isCurrent(_IncomingNearbyMeta meta) =>
      identical(_incomingMetas[meta.payloadId], meta);

  /// Shows the accept prompt for [files], keyed by local transfer id. Returns
  /// null when the user takes none or the sender leaves.
  Future<_NearbyAnswer?> _askToReceive(
    String endpointId,
    Map<String, _AnnouncedNearbyFile> files, {
    required _NearbyPrompt prompt,
    String? code,
  }) async {
    try {
      final storageHealth = Zap.find<StorageHealthService>();
      while (!prompt.watch.isGone) {
        final initialDirectory = await _receivePrefs.initialDirectory();
        final initialHealth = await storageHealth.checkIncomingCapacity(
          directoryPath: initialDirectory,
          bytesNeeded: _totalSize(files.values),
        );
        if (prompt.watch.isGone) return null;
        final decision = await _promptNearbyAcceptance(
          files,
          senderLabel: _senderLabel(endpointId),
          initialDirectory: initialDirectory,
          availableBytes: initialHealth.availableBytes,
          prompt: prompt,
          code: code,
        );
        final acceptedIds = {
          for (final id in decision?.acceptedFileIds ?? const <String>[])
            if (files.containsKey(id)) id,
        };
        if (decision == null || acceptedIds.isEmpty) return null;
        final finalHealth = await storageHealth.checkIncomingCapacity(
          directoryPath: decision.destinationDirectory,
          bytesNeeded: _totalSize(acceptedIds.map((id) => files[id]!)),
        );
        if (finalHealth.writable && finalHealth.enoughSpace) {
          return (
            acceptedIds: acceptedIds,
            saveTo: _AcceptedIncomingNearbyTransfer(
              destinationDirectory: decision.destinationDirectory,
              duplicatePolicy: decision.duplicatePolicy,
            ),
          );
        }
        // Ask again: the user can pick another folder.
        AppToast.error(
          AppCopy.text('ui708f6d67'),
          detail: finalHealth.errorMessage ?? AppCopy.text('ui9a8f1dc1'),
        );
      }
      return null;
    } catch (error) {
      Zap.log('NearbyNativeTransport: accept prompt failed: $error');
      return null;
    } finally {
      prompt.watch.dispose();
    }
  }

  int _totalSize(Iterable<_AnnouncedNearbyFile> files) =>
      files.fold(0, (sum, file) => sum + file.size);

  String _senderLabel(String endpointId) =>
      _peerCache[endpointId]?.displayName ??
      sanitizeSenderLabel(AppCopy.text('uiTargetNearbyDevice'),
          senderId: endpointId);

  Future<TransferAcceptDecision?> _promptNearbyAcceptance(
    Map<String, _AnnouncedNearbyFile> files, {
    required String senderLabel,
    required String initialDirectory,
    required int? availableBytes,
    required _NearbyPrompt prompt,
    required String? code,
  }) {
    final options = [
      for (final MapEntry(key: id, value: file) in files.entries)
        TransferAcceptFileOption(
          id: id,
          name: file.fileName,
          size: file.size,
          relativePath: file.relativePath,
        ),
    ];
    final debugPrompt = debugAcceptPrompt;
    if (debugPrompt != null) return debugPrompt(options, code);
    return TransferAcceptDialog.show(
      titleText: AppCopy.text('ui2a951d42'),
      // The name is whatever the other device calls itself.
      senderLabel: '$senderLabel · ${AppCopy.text('ui478d190e')}',
      summaryName: options.length == 1
          ? options.single.name
          : AppCopy.count(
              options.length, 'uiFileCountOne', 'uiFileCountMany'),
      sizeLabel: FileSizeFormatter.format(_totalSize(files.values)),
      fileOptions: options,
      initialDirectory: initialDirectory,
      initialDuplicatePolicy: _receivePrefs.duplicatePolicy,
      availableBytes: availableBytes,
      dismissWhen: prompt.watch.gone,
      notice: code == null
          ? null
          : VerificationCodeBody(
              message: AppCopy.text('ui5455f616', [senderLabel]),
              code: code,
            ),
    );
  }

  PendingReceivePlan _planFor(
    _IncomingNearbyMeta meta,
    _AcceptedIncomingNearbyTransfer accepted,
  ) =>
      PendingReceivePlan(
        destinationDirectory: accepted.destinationDirectory,
        duplicatePolicy: accepted.duplicatePolicy,
        files: [
          ReceiveFilePlan(
            fileName: meta.fileName,
            size: meta.size,
            transferId: meta.transferId,
            relativePath: meta.relativePath,
            sha256: meta.sha256,
          ),
        ],
      );
}
