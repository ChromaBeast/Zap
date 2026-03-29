part of '../remote_share_controller.dart';

class _RecentSendCandidate {
  const _RecentSendCandidate({
    required this.name,
    required this.path,
    required this.size,
    required this.sentAt,
    required this.targetLabel,
  });

  final String name;
  final String path;
  final int size;
  final DateTime sentAt;
  final String targetLabel;
}

class _RecentSendSelection {
  const _RecentSendSelection.files(this.files) : browse = false;
  const _RecentSendSelection.browse()
      : files = const <PlatformFile>[],
        browse = true;

  final List<PlatformFile> files;
  final bool browse;
}

mixin _RemoteSharePickerMixin
    on
        _RemoteShareStateMixin,
        _RemoteShareFriendSendMixin,
        _RemoteShareDeviceSendMixin,
        _RemoteSharePickerTargetFlowMixin,
        _RemoteSharePickerFileSelectionMixin,
        _RemoteSharePickerRecentMixin {
  @override
  Future<void> showSendTargetPicker({
    bool pickIfEmpty = false,
    bool allowChangeFiles = true,
  }) async {
    if (pickIfEmpty && selectedFiles.isEmpty) {
      await pickFilesForSend(replaceSelection: true);
    }
    if (selectedFiles.isEmpty) {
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

  @override
  Future<bool> pickFilesForSend({
    bool replaceSelection = true,
    bool allowRecentSuggestions = true,
  }) async {
    if (!allowRecentSuggestions) {
      _suppressRecentSendSuggestionsForSession();
    }

    if (allowRecentSuggestions && !_suppressRecentSendSuggestions) {
      final recentFiles = await _loadRecentSendCandidates();
      if (recentFiles.isNotEmpty) {
        final selection = await _showRecentSendSheet(recentFiles);
        if (selection == null) {
          return false;
        }
        if (!selection.browse) {
          _resumeRecentSendSuggestions();
          _mergeSelectedFiles(
            selection.files.map(ShareableFile.fromPlatformFile),
            replaceSelection: replaceSelection,
          );
          return selectedFiles.isNotEmpty;
        }
        _suppressRecentSendSuggestionsForSession();
      }
    }

    await pickFiles(replaceSelection: replaceSelection);
    return selectedFiles.isNotEmpty;
  }
}
