part of 'history_feature_state.dart';

extension HistoryFeatureStateResend on HistoryFeatureState {
  Iterable<DeviceModel> get _ownDevices => Zap.isRegistered<DeviceService>()
      ? Zap.find<DeviceService>().myDevices
      : const <DeviceModel>[];

  /// History row peer label with own-device ids mapped to device names.
  String peerLabelFor(String raw) => historyPeerLabel(
        raw,
        devices: _ownDevices.map((d) => (id: d.id, name: d.name)),
      );

  Future<void> resendEntry(TransferHistoryTableData item) async {
    if (!await _hasFile(item)) {
      AppToast.info(AppCopy.text('uia8594442'));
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
          contentKind: metadataFor(item)?.contentKind ?? ShareContentKind.file,
        ),
      ]);
      if (Zap.currentRoute != AppRoutes.fileSelection) {
        Zap.toNamed(AppRoutes.fileSelection);
      }
      AppToast.info(AppCopy.text('uifed724f6'));
    } catch (e) {
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: AppCopy.text('ui37b532df'),
        fallbackDetail: AppCopy.text('ui659e4021'),
      );
    }
  }

  Future<void> resendBatch(String? batchId) async {
    final items = entriesForBatch(batchId);
    if (items.isEmpty) {
      AppToast.info(AppCopy.text('uiba26331a'));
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
          contentKind: metadataFor(item)?.contentKind ?? ShareContentKind.file,
        ),
      );
    }
    if (shareableFiles.isEmpty) {
      AppToast.info(AppCopy.text('uic658d87d'));
      return;
    }

    final remoteShare = _remoteShareController();
    final firstMetadata =
        _metadataService.metadataForBatch(batchId).firstOrNull;

    if (firstMetadata?.targetKind == TransferTargetKind.device) {
      final device = _ownDevices.firstWhereOrNull(
        (candidate) => candidate.id == firstMetadata?.targetDeviceId,
      );
      if (device != null) {
        AppToast.info(AppCopy.text('ui56056156', [(device.name).toString()]));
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
        AppToast.info(AppCopy.text('ui56056156', [(fName).toString()]));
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
