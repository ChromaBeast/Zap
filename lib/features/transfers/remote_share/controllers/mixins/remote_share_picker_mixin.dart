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
