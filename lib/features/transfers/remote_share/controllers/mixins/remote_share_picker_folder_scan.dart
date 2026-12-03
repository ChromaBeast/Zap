part of '../remote_share_workflow.dart';

/// Folder picking: enumerates the chosen directory with live progress, skips
/// unreadable entries instead of failing the whole share, and can be cancelled.
mixin _RemoteSharePickerFolderScanMixin
    on
        _RemoteShareStateMixin,
        _RemoteShareFriendSendMixin,
        _RemoteShareDeviceSendMixin,
        _RemoteSharePickerTargetFlowMixin,
        _RemoteSharePickerFileSelectionMixin {
  final folderScanState = const FolderScanState().signal;
  VoidCallback? _cancelActiveFolderScan;

  /// Stops the folder enumeration in progress, keeping the prior selection.
  void cancelFolderScan() => _cancelActiveFolderScan?.call();

  Future<void> pickFolder({bool replaceSelection = false}) async {
    if (kIsWeb) {
      AppToast.info(
        AppCopy.text('uie1be7ddb'),
        detail: AppCopy.text('uia55cd584'),
      );
      return;
    }
    if (folderScanState.value.isScanning) return;

    var cancelled = false;
    var unreadableCount = 0;
    try {
      // dart:io needs a path; pickDirectory() returns a content:// Uri on Android.
      // ignore: deprecated_member_use
      final directoryPath = await FilePicker.getDirectoryPath(
        dialogTitle: AppCopy.text('uif0a1b2c3'),
      );
      if (directoryPath == null || directoryPath.isEmpty) return;
      _cancelActiveFolderScan = () => cancelled = true;
      folderScanState.value = const FolderScanState(isScanning: true);
      final folderFiles = await ShareableFile.fromDirectory(
        directoryPath,
        onUnreadable: (path) {
          unreadableCount++;
          Zap.log('RemoteShare: skipped unreadable folder entry: $path');
        },
        onProgress: (filesFound) => folderScanState.value =
            FolderScanState(isScanning: true, filesFound: filesFound),
        isCancelled: () => cancelled,
      );
      final skippedTitle = unreadableCount > 0
          ? AppCopy.text('ui3c9d5e71', [unreadableCount.toString()])
          : null;
      if (folderFiles.isEmpty) {
        AppToast.info(
          AppCopy.text('ui52b8bfaa'),
          detail: skippedTitle ?? AppCopy.text('uiaa3f8ce0'),
        );
        return;
      }
      _mergeSelectedFiles(
        folderFiles,
        replaceSelection: replaceSelection,
      );
      final addedDetail = AppCopy.count(
          folderFiles.length, 'uiFilesAddedOne', 'uiec8c7db2', [
        directoryPath.split(Platform.pathSeparator).last,
      ]);
      if (skippedTitle != null) {
        AppToast.info(skippedTitle, detail: addedDetail);
      } else {
        AppToast.success(AppCopy.text('ui58742b43'), detail: addedDetail);
      }
    } on DirectoryScanCancelledException {
      return;
    } catch (e) {
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: AppCopy.text('ui939972b6'),
        fallbackDetail: AppCopy.text('uif99572e0'),
      );
    } finally {
      _cancelActiveFolderScan = null;
      folderScanState.value = const FolderScanState();
    }
  }
}
