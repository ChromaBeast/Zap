part of 'offline_nearby_service.dart';

extension OfflineNearbySendSupport on OfflineNearbyService {
  List<_OfflineNearbyOutgoingFile> _buildOutgoingFiles(
    List<ShareableFile> files,
    List<String>? transferIds,
    String targetLabel,
  ) {
    final descriptors = <_OfflineNearbyOutgoingFile>[];
    final batchId = DateTime.now().microsecondsSinceEpoch.toString();
    final providedIds =
        transferIds != null && transferIds.length == files.length
            ? transferIds
            : null;
    for (var i = 0; i < files.length; i += 1) {
      final transferId = providedIds?[i] ??
          'nearby_${DateTime.now().microsecondsSinceEpoch}_$i';
      _transferCleanupTimers.remove(transferId)?.cancel();
      _addTransfer(ActiveTransfer(
        routeLabel: 'Nearby',
        id: transferId,
        fileName: files[i].name,
        status: 'Preparing nearby transfer…',
        progress: 0.0,
        isDownload: false,
        targetLabel: targetLabel,
        batchIndex: i + 1,
        batchCount: files.length,
        phase: TransferUiPhase.preparing,
      ));
      _setTransferActions(transferId);
      if (Zap.isRegistered<TransferHistoryMetadataService>()) {
        Zap.find<TransferHistoryMetadataService>().stageTransfer(
          TransferHistoryMetadata(
            historyId: transferId,
            transferId: transferId,
            batchId: batchId,
            routeType: TransferRouteType.nearby,
            encrypted: true,
            verificationState: TransferVerificationState.none,
            sourcePath: files[i].path,
            contentKind: files[i].contentKind,
            targetKind: TransferTargetKind.nearby,
            startedAt: DateTime.now(),
            status: 'preparing',
          ),
        );
      }
      descriptors.add(
        _OfflineNearbyOutgoingFile(file: files[i], transferId: transferId),
      );
    }
    return descriptors;
  }

  void _armRetry(
    OfflineNearbyPeer peer,
    List<_OfflineNearbyOutgoingFile> descriptors,
  ) {
    final ids =
        descriptors.map((desc) => desc.transferId).toList(growable: false);
    for (final desc in descriptors) {
      _updateTransfer(
        desc.transferId,
        status: 'Failed (nearby)',
        detail: AppCopy.text('ui1a22b397'),
        phase: TransferUiPhase.failed,
      );
      _updateNearbyRecovery(
        [desc.transferId],
        status: 'Failed (nearby)',
        detail: AppCopy.text('ui1a22b397'),
      );
      _setTransferActions(
        desc.transferId,
        primaryLabel: AppCopy.text('ui8036af59'),
        primaryAction: () {
          for (final id in ids) {
            _transferCleanupTimers.remove(id)?.cancel();
            _setTransferActions(id);
          }
          unawaited(sendFilesToPeer(
            peer,
            descriptors.map((item) => item.file).toList(),
            transferIds: ids,
          ));
        },
        secondaryLabel: AppCopy.text('ui265915f3'),
        secondaryAction: () {
          _clearNearbyRecovery([desc.transferId]);
          _dismissTransfer(desc.transferId);
        },
      );
    }
  }

  Future<void> _logHistory({
    String? historyId,
    String? transferId,
    String? batchId,
    required String fileName,
    required int fileSize,
    required String userOrDeviceName,
    required bool isSender,
    required String status,
    String? filePath,
    TransferVerificationState verificationState =
        TransferVerificationState.none,
  }) async {
    final metadata = Zap.isRegistered<TransferHistoryMetadataService>()
        ? Zap.find<TransferHistoryMetadataService>()
        : null;
    final requestedId = historyId ?? transferId ?? const Uuid().v4();
    final effectiveHistoryId = isSender || metadata == null
        ? requestedId
        : await metadata.historyIdForReceived(requestedId);
    await Zap.find<HistoryService>().addEntry(
      TransferHistoryTableCompanion.insert(
        id: effectiveHistoryId,
        fileName: fileName,
        fileSize: fileSize,
        userOrDeviceName: userOrDeviceName,
        isSender: isSender,
        timestamp: DateTime.now(),
        status: status,
        filePath: d.Value<String?>(filePath),
      ),
    );
    if (metadata != null) {
      metadata.attachToHistory(
        effectiveHistoryId,
        transferId: transferId,
        received: !isSender,
        savedPath: isSender ? null : filePath,
        sourcePath: isSender ? filePath : null,
        completedAt: DateTime.now(),
        status: status,
        fallback: TransferHistoryMetadata(
          historyId: effectiveHistoryId,
          transferId: transferId,
          batchId: batchId,
          routeType: TransferRouteType.nearby,
          encrypted: true,
          verificationState: verificationState,
          senderLabel: isSender ? 'This device' : userOrDeviceName,
          receiverLabel: isSender ? userOrDeviceName : 'This device',
          savedPath: isSender ? null : filePath,
          sourcePath: isSender ? filePath : null,
          targetKind: TransferTargetKind.nearby,
          completedAt: DateTime.now(),
          status: status,
        ),
      );
    }
  }
}
