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
        'Pick files first',
        detail: 'Choose one or more files before selecting a target.',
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
    clearSelectedFiles();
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
