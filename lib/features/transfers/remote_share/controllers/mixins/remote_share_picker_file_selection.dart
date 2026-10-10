part of '../remote_share_workflow.dart';

mixin _RemoteSharePickerFileSelectionMixin
    on
        _RemoteShareStateMixin,
        _RemoteShareFriendSendMixin,
        _RemoteShareDeviceSendMixin,
        _RemoteSharePickerTargetFlowMixin {
  @override
  Future<bool> pickFilesForSend({
    bool replaceSelection = true,
    bool allowRecentSuggestions = true,
  });

  Future<void> pickFiles({
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    bool replaceSelection = false,
  }) async {
    try {
      final result = await FilePicker.pickFiles(
        type: type,
        allowedExtensions: type == FileType.custom ? allowedExtensions : null,
      );
      if (result.isNotEmpty) {
        final pickedFiles = await ShareableFile.fromPlatformFiles(result);
        _mergeSelectedFiles(
          pickedFiles,
          replaceSelection: replaceSelection,
        );
      }
    } catch (e) {
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: AppCopy.text('ui91d68789'),
        fallbackDetail: AppCopy.text('ui2194336e'),
      );
    }
  }

  Future<void> pickFolder({bool replaceSelection = false}) async {
    if (kIsWeb) {
      AppToast.info(
        AppCopy.text('uie1be7ddb'),
        detail: AppCopy.text('uia55cd584'),
      );
      return;
    }

    try {
      final directoryPath = await FilePicker.getDirectoryPath(
        dialogTitle: 'Select folder to share',
      );
      if (directoryPath == null || directoryPath.isEmpty) return;
      final folderFiles = await ShareableFile.fromDirectory(directoryPath);
      if (folderFiles.isEmpty) {
        AppToast.info(
          AppCopy.text('ui52b8bfaa'),
          detail: AppCopy.text('uiaa3f8ce0'),
        );
        return;
      }
      _mergeSelectedFiles(
        folderFiles,
        replaceSelection: replaceSelection,
      );
      AppToast.success(
        AppCopy.text('ui58742b43'),
        detail: AppCopy.text('uiec8c7db2', [
          (folderFiles.length).toString(),
          (directoryPath.split(Platform.pathSeparator).last).toString()
        ]),
      );
    } catch (e) {
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: AppCopy.text('ui939972b6'),
        fallbackDetail: AppCopy.text('uif99572e0'),
      );
    }
  }

  @override
  void replaceSelectedFiles(Iterable<ShareableFile> files) {
    _mergeSelectedFiles(
      files,
      replaceSelection: true,
    );
  }

  void _mergeSelectedFiles(
    Iterable<ShareableFile> files, {
    required bool replaceSelection,
  }) {
    final incoming = files.toList(growable: false);
    if (replaceSelection) {
      selectedFiles.clear();
    }
    final uniqueFiles = uniqueShareableFiles(
      incoming,
      existing: replaceSelection ? const [] : selectedFiles,
    );
    final skippedCount = incoming.length - uniqueFiles.length;
    if (skippedCount > 0) {
      selectionDedupeSummary.value = SelectionDedupeSummary(
        skippedCount: skippedCount,
        skippedNames: incoming
            .map((file) => file.name)
            .toSet()
            .difference(uniqueFiles.map((file) => file.name).toSet())
            .toList(growable: false),
      );
      AppToast.info(
        AppCopy.text('uicc0eb1a', [(skippedCount).toString()]),
      );
    } else {
      selectionDedupeSummary.value = const SelectionDedupeSummary();
    }
    selectedFiles.addAll(uniqueFiles);
  }

  void removeSelectedFile(ShareableFile file) => selectedFiles.remove(file);
  void clearSelectedFiles() => selectedFiles.clear();
  void reorderSelectedFiles(List<ShareableFile> files) {
    selectionSortMode.value = SelectionSortMode.manual;
    selectedFiles
      ..clear()
      ..addAll(files);
  }

  @override
  Future<void> sendSelectedFilesToDevice(DeviceModel device) async {
    if (!_ensureAuthenticatedForSend()) return;
    final files = List<ShareableFile>.from(selectedFiles);
    if (files.isEmpty) return;

    try {
      await Zap.find<SmartTransferCoordinator>()
          .sendToDevice(device, files, mode: sendMode.value);
      selectedFiles.clear();
      if (Zap.currentRoute == AppRoutes.fileSelection) {
        Zap.back();
      }
      AppToast.success(
        AppCopy.text('ui835808fb'),
        detail: AppCopy.text('ui856d5122',
            [(files.length).toString(), (device.name).toString()]),
      );
    } catch (e) {
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: AppCopy.text('ui8f6e8163'),
        fallbackDetail: AppCopy.text('ui6e13cbcb'),
      );
    }
  }

  @override
  Future<void> sendSelectedFilesToFriend(
    String targetUid,
    String friendName,
  ) async {
    if (!_ensureAuthenticatedForSend()) return;
    final files = List<ShareableFile>.from(selectedFiles);
    if (files.isEmpty) return;

    try {
      final friend = _friendsService.friends.firstWhereOrNull(
        (item) => item.friendUserId == targetUid,
      );
      if (friend != null) {
        await Zap.find<SmartTransferCoordinator>()
            .sendToFriend(friend, files, mode: sendMode.value);
      } else {
        if (sendMode.value == TransferSendMode.local) {
          throw StateError(
              'Local connection unavailable. Choose a nearby device on the same Wi-Fi or use Remote.');
        }
        await Zap.find<FriendShareRuntimeService>().queueSendBatch(
          files,
          targetUid,
          friendName: friendName,
        );
      }

      selectedFiles.clear();
      if (Zap.currentRoute == AppRoutes.fileSelection) {
        Zap.back();
      }

      AppToast.success(
        AppCopy.text('ui835808fb'),
        detail: AppCopy.text(
            'ui856d5122', [(files.length).toString(), (friendName).toString()]),
      );
    } catch (e) {
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: AppCopy.text('ui8f6e8163'),
        fallbackDetail: AppCopy.text('uiff9fd14e'),
      );
    }
  }

  Future<bool> sendSelectedFilesToNearbyPeer(OfflineNearbyPeer peer,
      {TransferSendMode? selectedMode}) async {
    if (!_ensureAuthenticatedForSend()) return false;
    final mode = selectedMode ?? sendMode.value;
    if (selectedFiles.isEmpty) {
      await pickFilesForSend(
        replaceSelection: true,
        allowRecentSuggestions: false,
      );
    }
    final files = List<ShareableFile>.from(selectedFiles);
    if (files.isEmpty) return false;

    try {
      await Zap.find<SmartTransferCoordinator>()
          .sendToNearbyPeer(peer, files, mode: mode);
      selectedFiles.clear();
      if (Zap.currentRoute == AppRoutes.fileSelection) {
        Zap.back();
      }
      AppToast.success(
        AppCopy.text('ui835808fb'),
        detail: AppCopy.text('ui856d5122',
            [(files.length).toString(), (peer.displayName).toString()]),
      );
      return true;
    } catch (e) {
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: AppCopy.text('ui8f6e8163'),
        fallbackDetail: AppCopy.text('ui5f8d9a4a'),
      );
      return false;
    }
  }

  Future<bool> sendSelectedFilesToQrTarget(QRConnectionTarget target) async {
    final mode = sendMode.value;
    if (mode != TransferSendMode.remote &&
        Zap.isRegistered<OfflineNearbyService>()) {
      final nearby = Zap.find<OfflineNearbyService>();
      final peer = await nearby.waitForDevicePeer(
        uid: target.uid,
        deviceId: target.deviceId,
        timeout: const Duration(milliseconds: 350),
      );
      if (peer != null && !peer.isExpired) {
        return sendSelectedFilesToNearbyPeer(peer, selectedMode: mode);
      }
    }
    if (mode == TransferSendMode.local) {
      AppToast.info(AppCopy.text('ui6d441aba'),
          detail: AppCopy.text('ui300cf4c9'));
      return false;
    }
    return _sendSelectedFilesToDirectTarget(
      targetUid: target.uid,
      targetDeviceId: target.deviceId,
      displayName: target.displayName,
      telemetryType: 'qr_direct_send',
      preference: DirectTransferPreference.preferDirect,
      sameLocalNetworkHint: null,
      pickIfEmpty: true,
    );
  }
}
