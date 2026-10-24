part of '../remote_share_workflow.dart';

mixin _RemoteSharePickerTargetFlowMixin
    on
        _RemoteShareStateMixin,
        _RemoteShareFriendSendMixin,
        _RemoteShareDeviceSendMixin {
  Future<bool> pickFilesForSend({
    bool replaceSelection = true,
    bool allowRecentSuggestions = true,
  });
  void replaceSelectedFiles(Iterable<ShareableFile> files);
  Future<void> showSendTargetPicker({
    bool pickIfEmpty = false,
    bool allowChangeFiles = true,
  });

  Future<bool> pickAndSendToDevice(DeviceModel device) async {
    final picked = await pickFilesForSend(
      replaceSelection: true,
      allowRecentSuggestions: false,
    );
    if (!picked || selectedFiles.isEmpty) {
      return false;
    }
    await sendFilesToDeviceAndRemember(device);
    return true;
  }

  Future<void> sendFilesToDeviceBatch(
    List<ShareableFile> files,
    DeviceModel device,
  ) async {
    final myUid = _authService.currentUser?.uid;
    if (myUid == null) {
      AppToast.error(AppCopy.text('ui894da8a3'));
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

  Future<DirectTransferConnection?> prepareDeviceConnection(
    DeviceModel device,
  ) async {
    final uid = _authService.currentUser?.uid;
    if (uid == null) return null;
    return _directTransferService.connectToTarget(
      target: DirectTransferTarget(
        recipientUid: uid,
        recipientDeviceId: device.id,
        displayName: device.name,
        sameLocalNetworkHint: _deviceService.isLikelySameLocalNetwork(device),
      ),
      allowLan: false,
      onStatus: (status, {detail}) {},
    );
  }

  Future<void> sendPreparedFilesToDeviceBatch(
    List<ShareableFile> files,
    DeviceModel device,
    DirectTransferConnection connection,
  ) async {
    final uid = _authService.currentUser?.uid;
    if (uid == null) throw StateError('You must be signed in to send files.');
    await _sendDirectFilesToTargetBatch(
      this,
      files: files,
      targetUid: uid,
      targetDeviceId: device.id,
      displayName: device.name,
      telemetryType: 'remote_device_send',
      preference: DirectTransferPreference.auto,
      sameLocalNetworkHint: _deviceService.isLikelySameLocalNetwork(device),
      preparedConnection: connection,
    );
  }

  Future<void> disposePreparedConnection(
    DirectTransferConnection connection,
  ) =>
      _directTransferService.closeConnection(
        connection: connection,
        reason: 'route_race_lost',
      );

  Future<void> sendFilesToDeviceAndRemember(DeviceModel device) async {
    final myUid = _authService.currentUser?.uid;
    if (myUid == null) {
      AppToast.error(AppCopy.text('ui894da8a3'));
      return;
    }
    Zap.find<SendTargetPreferencesService>().markDeviceUsed(
      ownerUid: myUid,
      device: device,
    );
    await sendSelectedFilesToDevice(device);
  }

  Future<bool> resendRecentFileToDevice(
    DeviceModel device, {
    required String filePath,
    required String fileName,
    int? fileSize,
  }) async {
    if (kIsWeb) {
      AppToast.info(
        AppCopy.text('uiee3b7825'),
        detail: AppCopy.text('ui7898aac4'),
      );
      return false;
    }
    final file = File(filePath);
    if (!await file.exists()) {
      AppToast.info(
        AppCopy.text('uie6036a04'),
        detail: AppCopy.text('ui4757389d', [(device.name).toString()]),
      );
      return false;
    }
    final myUid = _authService.currentUser?.uid;
    if (myUid == null) {
      AppToast.error(AppCopy.text('ui894da8a3'));
      return false;
    }
    final effectiveSize = fileSize ?? await file.length();
    Zap.find<SendTargetPreferencesService>().markDeviceUsed(
      ownerUid: myUid,
      device: device,
    );
    await Zap.find<SmartTransferCoordinator>().sendToDevice(
      device,
      [
        ShareableFile(
          name: fileName,
          path: filePath,
          size: effectiveSize,
        ),
      ],
      mode: sendMode.value,
    );
    return true;
  }

  Future<void> sendFilesToFriendAndRemember(Friend friend) async {
    Zap.find<SendTargetPreferencesService>().markFriendUsed(friend);
    final displayName = friend.friendDisplayName.isNotEmpty
        ? friend.friendDisplayName
        : friend.friendEmail;
    await sendSelectedFilesToFriend(friend.friendUserId, displayName);
  }

  Future<void> sendFilesToFriendBatch(
    List<ShareableFile> files,
    Friend friend,
  ) async {
    if (!_ensureAuthenticatedForSend()) return;
    final displayName = friend.friendDisplayName.isNotEmpty
        ? friend.friendDisplayName
        : friend.friendEmail;
    Zap.find<SendTargetPreferencesService>().markFriendUsed(friend);
    await Zap.find<FriendShareRuntimeService>().queueSendBatch(
      files,
      friend.friendUserId,
      friendName: displayName,
    );
  }

  Future<void> prepareFilesForPicker(List<ShareableFile> files) async {
    replaceSelectedFiles(files);
    if (Zap.currentRoute != AppRoutes.fileSelection) {
      await Zap.toNamed(AppRoutes.fileSelection);
      return;
    }
    await showSendTargetPicker(
      pickIfEmpty: false,
      allowChangeFiles: false,
    );
  }

  Future<void> sendFilesToFriendDeviceBatch(
    List<ShareableFile> files,
    Friend friend, {
    required String recipientDeviceId,
    bool forceRelay = false,
  }) async {
    final uid = _authService.currentUser?.uid;
    if (uid == null || friend.userId != uid || recipientDeviceId.isEmpty) {
      throw StateError(
          'A current friendship and selected device are required.');
    }
    // Direct sessions authorize the friend and bind signaling to this device;
    // the friend-wide request flow may instead be accepted by another device.
    await _sendDirectFilesToTargetBatch(
      this,
      files: files,
      targetUid: friend.friendUserId,
      targetDeviceId: recipientDeviceId,
      displayName: friend.friendDisplayName.isNotEmpty
          ? friend.friendDisplayName
          : friend.friendEmail,
      telemetryType: 'remote_friend_send',
      preference: forceRelay
          ? DirectTransferPreference.preferRelay
          : DirectTransferPreference.auto,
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
    if (!_ensureAuthenticatedForSend()) return false;
    if (sendMode.value == TransferSendMode.local) {
      AppToast.info(AppCopy.text('ui6d441aba'),
          detail: AppCopy.text('uie70470ef'));
      return false;
    }
    if (pickIfEmpty && selectedFiles.isEmpty) {
      await pickFilesForSend(
        replaceSelection: true,
        allowRecentSuggestions: false,
      );
    }

    final files = List<ShareableFile>.from(selectedFiles);
    if (files.isEmpty) return false;

    try {
      await _sendDirectFilesToTargetBatch(
        this,
        files: files,
        targetUid: targetUid,
        targetDeviceId: targetDeviceId,
        displayName: displayName,
        telemetryType: telemetryType,
        preference: preference,
        sameLocalNetworkHint: sameLocalNetworkHint,
      );
      selectedFiles.clear();
      if (Zap.currentRoute == AppRoutes.fileSelection) {
        Zap.back();
      }
      AppToast.success(
        AppCopy.text('ui835808fb'),
        detail: AppCopy.text('ui856d5122',
            [(files.length).toString(), (displayName).toString()]),
      );
      return true;
    } catch (e) {
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: AppCopy.text('ui8f6e8163'),
        fallbackDetail: AppCopy.text('uia79b77ff'),
      );
      return false;
    }
  }
}
