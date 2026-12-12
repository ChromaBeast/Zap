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
    final skippedFiles = <ShareableFile>[];
    final uniqueFiles = uniqueShareableFiles(
      incoming,
      existing: replaceSelection ? const [] : selectedFiles,
      onSkipped: skippedFiles.add,
    );
    final skippedCount = skippedFiles.length;
    if (skippedCount > 0) {
      selectionDedupeSummary.value = SelectionDedupeSummary(
        skippedCount: skippedCount,
        skippedNames:
            skippedFiles.map((file) => file.name).toList(growable: false),
      );
      AppToast.info(
        AppCopy.count(skippedCount, 'uiDuplicatesSkippedOne', 'uicc0eb1a'),
      );
    } else {
      selectionDedupeSummary.value = const SelectionDedupeSummary();
    }
    selectedFiles.addAll(uniqueFiles);
  }

  /// Adds [files] to the selection, skipping duplicates (desktop drops).
  void addSelectedFiles(Iterable<ShareableFile> files) =>
      _mergeSelectedFiles(files, replaceSelection: false);
  void removeSelectedFile(ShareableFile file) => selectedFiles.remove(file);
  void clearSelectedFiles() => selectedFiles.clear();

  /// Clears the selection and offers Undo, so a discard is never silent or
  /// final. Returns the restore callback the Undo button runs.
  VoidCallback discardSelectionWithUndo() {
    final previous = List<ShareableFile>.from(selectedFiles);
    selectedFiles.clear();
    void restore() {
      if (selectedFiles.isEmpty) selectedFiles.addAll(previous);
    }

    if (previous.isNotEmpty) {
      AppToast.info(
        AppCopy.count(
            previous.length, 'uiSelectionClearedOne', 'uiSelectionClearedMany'),
        actionLabel: AppCopy.text('uiUndo'),
        onAction: restore,
      );
    }
    return restore;
  }

  void reorderSelectedFiles(List<ShareableFile> files) {
    selectionSortMode.value = SelectionSortMode.manual;
    selectedFiles
      ..clear()
      ..addAll(files);
  }

  /// The selection stays set until a send finishes, so a second tap on the
  /// same target would deliver the batch twice. Returns the claim to release,
  /// or null when that send is still running.
  String? _claimSelectionSend(
      String target, String label, List<ShareableFile> files) {
    // Sorted, so reordering the selection mid-send still matches.
    final keys = files.map(shareableFileSelectionKey).toList()..sort();
    final key = '$target|${keys.join('|')}';
    if (_selectionSendsInFlight.add(key)) return key;
    AppToast.info(AppCopy.text('ui69e2109a', [label]));
    return null;
  }

  @override
  Future<void> sendSelectedFilesToDevice(DeviceModel device) async {
    if (!_ensureAuthenticatedForSend()) return;
    final files = List<ShareableFile>.from(selectedFiles);
    if (files.isEmpty) return;
    final claim =
        _claimSelectionSend('device:${device.id}', device.name, files);
    if (claim == null) return;

    try {
      await Zap.find<SmartTransferCoordinator>()
          .sendToDevice(device, files, mode: sendMode.value);
      selectedFiles.clear();
      if (Zap.currentRoute == AppRoutes.fileSelection) {
        Zap.back();
      }
      AppToast.success(
        AppCopy.text('ui835808fb'),
        detail: AppCopy.count(
            files.length, 'uiFilesQueuedOne', 'ui856d5122', [device.name]),
      );
    } catch (e) {
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: AppCopy.text('ui8f6e8163'),
        fallbackDetail: AppCopy.text('ui6e13cbcb'),
      );
    } finally {
      _selectionSendsInFlight.remove(claim);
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
    final claim = _claimSelectionSend('friend:$targetUid', friendName, files);
    if (claim == null) return;

    try {
      final friend = _friendsService.friends.firstWhereOrNull(
        (item) => item.friendUserId == targetUid,
      );
      if (friend != null) {
        await Zap.find<SmartTransferCoordinator>()
            .sendToFriend(friend, files, mode: sendMode.value);
      } else {
        if (sendMode.value == TransferSendMode.local) {
          AppToast.error(
            AppCopy.text('ui8f6e8163'),
            detail: AppCopy.text('uiLocalConnectionUnavailableDetail'),
          );
          return;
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
        detail: AppCopy.count(
            files.length, 'uiFilesQueuedOne', 'ui856d5122', [friendName]),
      );
    } catch (e) {
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: AppCopy.text('ui8f6e8163'),
        fallbackDetail: AppCopy.text('uiff9fd14e'),
      );
    } finally {
      _selectionSendsInFlight.remove(claim);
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
    final claim = _claimSelectionSend(
        'nearby:${peer.uid}:${peer.deviceId}', peer.displayName, files);
    if (claim == null) return false;

    try {
      await Zap.find<SmartTransferCoordinator>()
          .sendToNearbyPeer(peer, files, mode: mode);
      selectedFiles.clear();
      if (Zap.currentRoute == AppRoutes.fileSelection) {
        Zap.back();
      }
      AppToast.success(
        AppCopy.text('ui835808fb'),
        detail: AppCopy.count(
            files.length, 'uiFilesQueuedOne', 'ui856d5122', [peer.displayName]),
      );
      return true;
    } catch (e) {
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: AppCopy.text('ui8f6e8163'),
        fallbackDetail: AppCopy.text('ui5f8d9a4a'),
      );
      return false;
    } finally {
      _selectionSendsInFlight.remove(claim);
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
