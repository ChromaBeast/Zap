part of '../remote_share_workflow.dart';

mixin _RemoteSharePickerMixin
    on
        _RemoteShareStateMixin,
        _RemoteShareFriendSendMixin,
        _RemoteShareDeviceSendMixin,
        _RemoteSharePickerTargetFlowMixin,
        _RemoteSharePickerFileSelectionMixin {
  @override
  Future<void> showSendTargetPicker({
    bool pickIfEmpty = false,
    bool allowChangeFiles = true,
  }) async {
    if (!pickIfEmpty && selectedFiles.isEmpty) {
      AppToast.info(
        AppCopy.text('uibdb86db1'),
        detail: AppCopy.text('ui1d90bf8e'),
      );
      return;
    }
    final friendsService = _friendsService;
    await friendsService.loadCachedFriends();
    friendsService.ensureListening();
    await showSendTargetPickerSheet(
      this as RemoteShareWorkflow,
      allowChangeFiles: allowChangeFiles,
    );
  }

  Future<void> beginUnifiedSendFlow() {
    // Send starts fresh, but files left from an earlier flow can be undone
    // back rather than silently dropped.
    discardSelectionWithUndo();
    return showSendTargetPicker(
      pickIfEmpty: true,
      allowChangeFiles: false,
    );
  }

  @override
  Future<bool> pickFilesForSend({
    bool replaceSelection = true,
    bool allowRecentSuggestions = true,
  }) async {
    await pickFiles(replaceSelection: replaceSelection);
    return selectedFiles.isNotEmpty;
  }
}

mixin _RemoteShareDeviceSendMixin
    on _RemoteShareStateMixin, _RemoteShareDirectTransferMixin {
  Future<void> sendFileToDevice(DeviceModel device) async {
    if (!_ensureAuthenticatedForSend()) return;
    final mode = sendMode.value;
    try {
      final result = await FilePicker.pickFiles();
      if (result.isEmpty) return;
      final files = await ShareableFile.fromPlatformFiles(result);
      await Zap.find<SmartTransferCoordinator>().sendToDevice(
        device,
        files,
        mode: mode,
      );
    } catch (e) {
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: AppCopy.text('ui9a1e579f'),
        fallbackDetail: AppCopy.text('ui43abdc9'),
      );
    }
  }
}

mixin _RemoteShareExternalShareMixin on _RemoteShareStateMixin {
  void onFilesShared(List<dynamic> files) {
    if (files.isEmpty) return;
    final shareableFiles = <ShareableFile>[];
    final seenPaths = <String>{};
    for (final file in files) {
      final path = (file.path as String?)?.trim();
      if (path == null || path.isEmpty || !seenPaths.add(path)) {
        continue;
      }
      shareableFiles.add(
        ShareableFile(
          name: path.split(Platform.pathSeparator).last,
          path: path,
          size: File(path).lengthSync(),
        ),
      );
    }
    if (shareableFiles.isEmpty) return;

    final controller = this as RemoteShareWorkflow;
    controller.replaceSelectedFiles(shareableFiles);
    unawaited(controller.showSendTargetPicker(
      pickIfEmpty: false,
      allowChangeFiles: true,
    ));
  }
}
