part of 'history_feature_state.dart';

extension HistoryFeatureStateResend on HistoryFeatureState {
  Future<void> resendEntry(TransferHistoryTableData item) async {
    if (!await _hasFile(item)) {
      AppToast.info('File is no longer available');
      return;
    }

    try {
      final path = item.filePath!;
      final file = File(path);
      final remoteShare = _remoteShareController();
      remoteShare.replaceSelectedFiles([
        ShareableFile(
          name: p.basename(path),
          size: await file.length(),
          path: path,
        ),
      ]);
      if (Zap.currentRoute != AppRoutes.fileSelection) {
        Zap.toNamed(AppRoutes.fileSelection);
      }
      AppToast.info('File ready. Choose a target to send.');
    } catch (e) {
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: 'Could not prepare resend',
        fallbackDetail: 'Please check file availability and retry.',
      );
    }
  }

  Future<void> resendBatch(String? batchId) async {
    final items = entriesForBatch(batchId);
    if (items.isEmpty) {
      AppToast.info('Batch is no longer available');
      return;
    }

    final shareableFiles = <ShareableFile>[];
    for (final item in items) {
      final path = item.filePath;
      if (path == null || path.isEmpty) continue;
      if (!await _fileActions.exists(path)) continue;
      final file = File(path);
      shareableFiles.add(
        ShareableFile(
          name: p.basename(path),
          path: path,
          size: await file.length(),
        ),
      );
    }
    if (shareableFiles.isEmpty) {
      AppToast.info('Files are no longer available');
      return;
    }

    final remoteShare = _remoteShareController();
    final firstMetadata =
        _metadataService.metadataForBatch(batchId).firstOrNull;

    if (firstMetadata?.targetKind == TransferTargetKind.device) {
      final device = Zap.find<DeviceService>().myDevices.firstWhereOrNull(
            (candidate) => candidate.id == firstMetadata?.targetDeviceId,
          );
      if (device != null) {
        AppToast.info('Sending to ${device.name} again…');
        await remoteShare.sendFilesToDeviceBatch(shareableFiles, device);
        return;
      }
    }

    if (firstMetadata?.targetKind == TransferTargetKind.friend) {
      final friend = Zap.find<FriendsService>().friends.firstWhereOrNull(
            (candidate) => candidate.friendUserId == firstMetadata?.targetUid,
          );
      if (friend != null) {
        final fName = friend.friendDisplayName.isNotEmpty
            ? friend.friendDisplayName
            : (friend.friendEmail.contains('@')
                ? friend.friendEmail.split('@').first
                : 'Friend');
        AppToast.info('Sending to $fName again…');
        await remoteShare.sendFilesToFriendBatch(shareableFiles, friend);
        return;
      }
    }

    await remoteShare.prepareFilesForPicker(shareableFiles);
  }

  RemoteShareWorkflow _remoteShareController() {
    return Zap.isRegistered<RemoteShareWorkflow>()
        ? Zap.find<RemoteShareWorkflow>()
        : Zap.put(RemoteShareWorkflow(), permanent: true);
  }
}
