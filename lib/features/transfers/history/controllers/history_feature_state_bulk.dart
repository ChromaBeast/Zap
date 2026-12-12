part of 'history_feature_state.dart';

extension HistoryFeatureStateBulk on HistoryFeatureState {
  void toggleBulkSelectionMode([bool? enabled]) {
    final nextEnabled = enabled ?? !bulkState.value.enabled;
    bulkState.value = HistoryBulkSelectionState(enabled: nextEnabled, ids: {});
    // A shrink deferred while selecting happens once selection ends.
    if (!nextEnabled && !isNarrowed) _resetHistoryWindow();
  }

  void toggleBulkEntry(String id) {
    final ids = bulkState.value.ids.toSet();
    if (ids.contains(id)) {
      ids.remove(id);
    } else {
      ids.add(id);
    }
    bulkState.value = bulkState.value.copyWith(ids: ids);
  }

  Future<void> removeSelectedEntries({bool deleteFile = false}) async {
    final selectedIds = bulkState.value.ids.toList(growable: false);
    if (selectedIds.isEmpty) return;

    var removed = 0;
    var failed = 0;
    for (final id in selectedIds) {
      // Selected ids can sit outside the loaded window; resolve them by id.
      // Ids that no longer exist count as failed so the summary never
      // over-reports.
      final entry = history.firstWhereOrNull((item) => item.id == id) ??
          await _lookupEntry(id);
      final ok = entry != null &&
          await removeEntry(entry, deleteFile: deleteFile, showToast: false);
      ok ? removed++ : failed++;
    }
    toggleBulkSelectionMode(false);
    bulkSummaryToast(removed: removed, failed: failed);
  }

  Future<TransferHistoryTableData?> _lookupEntry(String id) async {
    try {
      return await _historyService.getEntry(id);
    } catch (e) {
      Zap.log('HistoryFeatureState: entry lookup failed: $e');
      return null;
    }
  }

  /// One toast for a whole bulk removal ("N removed, M failed").
  void bulkSummaryToast({required int removed, required int failed}) {
    final message = failed == 0
        ? AppCopy.count(removed, 'uiBulkRemovedOne', 'uiBulkRemovedOther')
        : AppCopy.text('uiBulkRemovedFailed', ['$removed', '$failed']);
    if (removed == 0) {
      AppToast.error(message);
    } else if (failed == 0) {
      AppToast.success(message);
    } else {
      AppToast.info(message);
    }
  }

  Future<void> resendSelectedEntries() async {
    final selectedIds = bulkState.value.ids.toList(growable: false);
    if (selectedIds.isEmpty) return;

    final selectedEntries = history
        .where((entry) => selectedIds.contains(entry.id))
        .toList(growable: false);
    if (selectedEntries.isEmpty) return;

    final shareableFiles = <ShareableFile>[];
    var skipped = selectedIds.length - selectedEntries.length;
    for (final entry in selectedEntries) {
      final path = entry.filePath;
      if (path == null || path.isEmpty || !await _fileActions.exists(path)) {
        skipped++;
        continue;
      }
      final file = File(path);
      shareableFiles.add(
        ShareableFile(
          name: p.basename(path),
          path: path,
          size: await file.length(),
          contentKind: metadataFor(entry)?.contentKind ?? ShareContentKind.file,
        ),
      );
    }

    if (shareableFiles.isEmpty) {
      AppToast.info(AppCopy.text('ui9ed8952'));
      return;
    }

    await _remoteShareController().prepareFilesForPicker(shareableFiles);
    toggleBulkSelectionMode(false);
    if (Zap.currentRoute != AppRoutes.fileSelection) {
      Zap.toNamed(AppRoutes.fileSelection);
    }
    AppToast.success(
        AppCopy.text('uic2540667', [(shareableFiles.length).toString()]));
    if (skipped > 0) _skippedToast(skipped);
  }

  void _skippedToast(int skipped) => AppToast.info(
      AppCopy.count(skipped, 'uiBulkSkippedOne', 'uiBulkSkippedOther'));

  Future<void> shareSelectedEntries() async {
    final files = <XFile>[];
    var skipped = 0;
    for (final entry in history) {
      if (!bulkState.value.ids.contains(entry.id)) continue;
      final path = entry.filePath;
      if (path == null || path.isEmpty || !await _fileActions.exists(path)) {
        skipped++;
        continue;
      }
      files.add(XFile(path));
    }
    if (files.isEmpty) {
      AppToast.info(AppCopy.text('ui9ed8952'));
      return;
    }
    if (skipped > 0) _skippedToast(skipped);
    await SharePlus.instance.share(ShareParams(files: files));
  }
}
