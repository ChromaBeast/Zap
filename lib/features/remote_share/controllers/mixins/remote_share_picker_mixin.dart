part of '../remote_share_controller.dart';

mixin _RemoteSharePickerMixin
    on
        _RemoteShareStateMixin,
        _RemoteShareFriendSendMixin,
        _RemoteShareDeviceSendMixin {
  Future<void> showSendTargetPicker({
    bool pickIfEmpty = false,
    bool allowChangeFiles = true,
  }) async {
    if (pickIfEmpty && selectedFiles.isEmpty) {
      await pickFiles(replaceSelection: true);
    }
    if (selectedFiles.isEmpty) {
      AppToast.info('Pick files first',
          detail: 'Choose one or more files before selecting a target.');
      return;
    }
    final friendsService = _friendsService;
    await friendsService.loadCachedFriends();
    friendsService.ensureListening();
    await showSendTargetPickerSheet(
      this as RemoteShareController,
      allowChangeFiles: allowChangeFiles,
    );
  }

  Future<void> beginUnifiedSendFlow() {
    return showSendTargetPicker(
      pickIfEmpty: true,
      allowChangeFiles: true,
    );
  }

  Future<void> sendFilesToDeviceBatch(
    List<ShareableFile> files,
    DeviceModel device,
  ) async {
    final myUid = _authService.currentUser?.uid;
    if (myUid == null) {
      AppToast.error('You must be signed in to send files');
      return;
    }
    await _sendDirectFilesToTargetBatch(
      this,
      files: files,
      targetUid: myUid,
      targetDeviceId: device.id,
      displayName: device.name,
      telemetryType: 'remote_device_send',
      preference: DirectTransferPreference.auto,
      sameLocalNetworkHint: _deviceService.isLikelySameLocalNetwork(device),
    );
  }

  Future<void> sendFilesToDeviceAndRemember(DeviceModel device) async {
    final myUid = _authService.currentUser?.uid;
    if (myUid == null) {
      AppToast.error('You must be signed in to send files');
      return;
    }
    Get.find<SendTargetPreferencesService>().markDeviceUsed(
      ownerUid: myUid,
      device: device,
    );
    await sendSelectedFilesToDevice(device);
  }

  Future<void> sendFilesToFriendAndRemember(Friend friend) async {
    Get.find<SendTargetPreferencesService>().markFriendUsed(friend);
    final displayName = friend.friendDisplayName.isNotEmpty
        ? friend.friendDisplayName
        : friend.friendEmail;
    await sendSelectedFilesToFriend(friend.friendUserId, displayName);
  }

  Future<void> sendFilesToFriendBatch(
    List<ShareableFile> files,
    Friend friend,
  ) async {
    final displayName = friend.friendDisplayName.isNotEmpty
        ? friend.friendDisplayName
        : friend.friendEmail;
    Get.find<SendTargetPreferencesService>().markFriendUsed(friend);
    await Get.find<FriendShareController>().queueSendBatch(
      files,
      friend.friendUserId,
      friendName: displayName,
    );
  }

  Future<void> prepareFilesForPicker(List<PlatformFile> files) async {
    replaceSelectedPlatformFiles(files);
    if (Get.currentRoute != AppRoutes.fileSelection) {
      await Get.toNamed(AppRoutes.fileSelection);
      return;
    }
    await showSendTargetPicker(
      pickIfEmpty: false,
      allowChangeFiles: false,
    );
  }

  Future<bool> _sendSelectedFilesToDirectTarget({
    required String targetUid,
    required String targetDeviceId,
    required String displayName,
    required String telemetryType,
    required DirectTransferPreference preference,
    bool? sameLocalNetworkHint,
    bool pickIfEmpty = false,
  }) async {
    if (pickIfEmpty && selectedFiles.isEmpty) {
      await pickFiles(replaceSelection: true);
    }

    final files = List<ShareableFile>.from(selectedFiles);
    if (files.isEmpty) return false;

    selectedFiles.clear();
    if (Get.currentRoute == AppRoutes.fileSelection) {
      Get.back();
    }

    unawaited(_sendDirectFilesToTargetBatch(
      this,
      files: files,
      targetUid: targetUid,
      targetDeviceId: targetDeviceId,
      displayName: displayName,
      telemetryType: telemetryType,
      preference: preference,
      sameLocalNetworkHint: sameLocalNetworkHint,
    ));

    AppToast.success(
      'Transfer started',
      detail: '${files.length} file(s) queued for $displayName.',
    );
    return true;
  }

  Future<void> pickFiles({
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    bool replaceSelection = false,
  }) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: type,
        allowedExtensions: type == FileType.custom ? allowedExtensions : null,
        withReadStream: kIsWeb,
        allowMultiple: true,
      );
      if (result != null) {
        final pickedFiles =
            result.files.map(ShareableFile.fromPlatformFile).toList();
        _mergeSelectedFiles(
          pickedFiles,
          replaceSelection: replaceSelection,
        );
      }
    } catch (e) {
      AppToast.error('Failed to pick files', detail: e.toString());
    }
  }

  Future<void> pickFolder({bool replaceSelection = false}) async {
    if (kIsWeb) {
      AppToast.info(
        'Folders are not supported here',
        detail: 'Folder picking is available on mobile and desktop builds.',
      );
      return;
    }

    try {
      final directoryPath = await FilePicker.platform.getDirectoryPath(
        dialogTitle: 'Select folder to share',
      );
      if (directoryPath == null || directoryPath.isEmpty) return;
      final folderFiles = await ShareableFile.fromDirectory(directoryPath);
      if (folderFiles.isEmpty) {
        AppToast.info(
          'Folder is empty',
          detail: 'Choose a folder that contains files to share.',
        );
        return;
      }
      _mergeSelectedFiles(
        folderFiles,
        replaceSelection: replaceSelection,
      );
      AppToast.success(
        'Folder added',
        detail:
            '${folderFiles.length} file(s) added from ${directoryPath.split(Platform.pathSeparator).last}.',
      );
    } catch (e) {
      AppToast.error('Failed to pick folder', detail: e.toString());
    }
  }

  void replaceSelectedPlatformFiles(Iterable<PlatformFile> files) {
    _mergeSelectedFiles(
      files.map(ShareableFile.fromPlatformFile),
      replaceSelection: true,
    );
  }

  void _mergeSelectedFiles(
    Iterable<ShareableFile> files, {
    required bool replaceSelection,
  }) {
    if (replaceSelection) {
      selectedFiles.clear();
    }
    final uniqueFiles = uniqueShareableFiles(
      files,
      existing: replaceSelection ? const [] : selectedFiles,
    );
    selectedFiles.addAll(uniqueFiles);
  }

  void removeSelectedFile(ShareableFile file) => selectedFiles.remove(file);
  void clearSelectedFiles() => selectedFiles.clear();

  @override
  Future<void> sendSelectedFilesToDevice(DeviceModel device) async {
    final myUid = _authService.currentUser?.uid;
    if (myUid == null) {
      AppToast.error('You must be signed in to send files');
      return;
    }
    await _sendSelectedFilesToDirectTarget(
      targetUid: myUid,
      targetDeviceId: device.id,
      displayName: device.name,
      telemetryType: 'remote_device_send',
      preference: DirectTransferPreference.auto,
      sameLocalNetworkHint: _deviceService.isLikelySameLocalNetwork(device),
    );
  }

  @override
  Future<void> sendSelectedFilesToFriend(
      String targetUid, String friendName) async {
    final friendCtrl = Get.find<FriendShareController>();
    final files = List<ShareableFile>.from(selectedFiles);
    if (files.isEmpty) return;

    selectedFiles.clear();
    if (Get.currentRoute == AppRoutes.fileSelection) {
      Get.back();
    }

    unawaited(
        friendCtrl.queueSendBatch(files, targetUid, friendName: friendName));

    AppToast.success(
      'Transfer started',
      detail: '${files.length} file(s) queued for $friendName.',
    );
  }

  Future<bool> sendSelectedFilesToNearbyPeer(OfflineNearbyPeer peer) async {
    if (selectedFiles.isEmpty) {
      await pickFiles(replaceSelection: true);
    }
    final files = List<ShareableFile>.from(selectedFiles);
    if (files.isEmpty) return false;

    selectedFiles.clear();
    if (Get.currentRoute == AppRoutes.fileSelection) {
      Get.back();
    }

    unawaited(Get.find<OfflineNearbyService>().sendFilesToPeer(peer, files));
    AppToast.success(
      'Transfer started',
      detail: '${files.length} file(s) queued for ${peer.displayName}.',
    );
    return true;
  }

  Future<bool> sendSelectedFilesToQrTarget(QRConnectionTarget target) {
    return _sendSelectedFilesToDirectTarget(
      targetUid: target.uid,
      targetDeviceId: target.deviceId,
      displayName: target.displayName,
      telemetryType: 'qr_direct_send',
      preference: DirectTransferPreference.preferDirect,
      sameLocalNetworkHint: false,
      pickIfEmpty: true,
    );
  }
}
