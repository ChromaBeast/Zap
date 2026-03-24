part of 'offline_nearby_service.dart';

extension OfflineNearbySendSupport on OfflineNearbyService {
  List<_OfflineNearbyOutgoingFile> _buildOutgoingFiles(
    List<ShareableFile> files,
    List<String>? transferIds,
  ) {
    final descriptors = <_OfflineNearbyOutgoingFile>[];
    final providedIds =
        transferIds != null && transferIds.length == files.length
            ? transferIds
            : null;
    for (var i = 0; i < files.length; i += 1) {
      final transferId = providedIds?[i] ??
          'nearby_${DateTime.now().microsecondsSinceEpoch}_$i';
      _transferCleanupTimers.remove(transferId)?.cancel();
      _addTransfer(ActiveTransfer(
        id: transferId,
        fileName: files[i].name,
        status: 'Preparing nearby transfer...',
        progress: 0.0,
        isDownload: false,
      ));
      _setTransferActions(transferId);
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
        detail: 'Tap Retry to continue on the same local network.',
      );
      _updateNearbyRecovery(
        [desc.transferId],
        status: 'Failed (nearby)',
        detail: 'Tap Retry to continue on the same local network.',
      );
      _setTransferActions(
        desc.transferId,
        primaryLabel: 'Retry',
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
        secondaryLabel: 'Dismiss',
        secondaryAction: () {
          _clearNearbyRecovery([desc.transferId]);
          _dismissTransfer(desc.transferId);
        },
      );
    }
  }

  Future<void> _logHistory({
    required String fileName,
    required int fileSize,
    required String userOrDeviceName,
    required bool isSender,
    required String status,
    String? filePath,
  }) async {
    await Get.find<HistoryService>().addEntry(
      TransferHistoryTableCompanion.insert(
        id: const Uuid().v4(),
        fileName: fileName,
        fileSize: fileSize,
        userOrDeviceName: userOrDeviceName,
        isSender: isSender,
        timestamp: DateTime.now(),
        status: status,
        filePath: d.Value<String?>(filePath),
      ),
    );
  }
}
