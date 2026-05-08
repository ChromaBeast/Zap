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
      remoteShare.replaceSelectedPlatformFiles([
        PlatformFile(
          name: p.basename(path),
          size: await file.length(),
          path: path,
        ),
      ]);
      if (AppResources.currentRoute != AppRoutes.fileSelection) {
        AppResources.toNamed(AppRoutes.fileSelection);
      }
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

    final platformFiles = <PlatformFile>[];
    for (final item in items) {
      final path = item.filePath;
      if (path == null || path.isEmpty) continue;
      if (!await _fileActions.exists(path)) continue;
      final file = File(path);
      platformFiles.add(
        PlatformFile(
          name: p.basename(path),
          path: path,
          size: await file.length(),
        ),
      );
    }
    if (platformFiles.isEmpty) {
      AppToast.info('Files are no longer available');
      return;
    }

    final remoteShare = _remoteShareController();
    final firstMetadata =
        _metadataService.metadataForBatch(batchId).firstOrNull;
    final shareableFiles = platformFiles
        .map(ShareableFile.fromPlatformFile)
        .toList(growable: false);

    if (firstMetadata?.targetKind == TransferTargetKind.device) {
      final device = AppResources.find<DeviceService>().myDevices.firstWhereOrNull(
            (candidate) => candidate.id == firstMetadata?.targetDeviceId,
          );
      if (device != null) {
        await remoteShare.sendFilesToDeviceBatch(shareableFiles, device);
        return;
      }
    }

    if (firstMetadata?.targetKind == TransferTargetKind.friend) {
      final friend = AppResources.find<FriendsService>().friends.firstWhereOrNull(
            (candidate) => candidate.friendUserId == firstMetadata?.targetUid,
          );
      if (friend != null) {
        await remoteShare.sendFilesToFriendBatch(shareableFiles, friend);
        return;
      }
    }

    await remoteShare.prepareFilesForPicker(platformFiles);
  }

  RemoteShareWorkflow _remoteShareController() {
    return AppResources.isRegistered<RemoteShareWorkflow>()
        ? AppResources.find<RemoteShareWorkflow>()
        : AppResources.put(RemoteShareWorkflow(), permanent: true);
  }
}
