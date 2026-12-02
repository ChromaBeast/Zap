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

    for (final id in selectedIds) {
      final entry = history.firstWhereOrNull((item) => item.id == id);
      if (entry != null) {
        await removeEntry(entry, deleteFile: deleteFile);
      }
    }
    toggleBulkSelectionMode(false);
  }

  Future<void> resendSelectedEntries() async {
    final selectedIds = bulkState.value.ids.toList(growable: false);
    if (selectedIds.isEmpty) return;

    final selectedEntries = history
        .where((entry) => selectedIds.contains(entry.id))
        .toList(growable: false);
    if (selectedEntries.isEmpty) return;

    final shareableFiles = <ShareableFile>[];
    for (final entry in selectedEntries) {
      final path = entry.filePath;
      if (path == null || path.isEmpty) continue;
      if (!await _fileActions.exists(path)) continue;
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
  }

  Future<void> shareSelectedEntries() async {
    final files = <XFile>[];
    for (final entry in history) {
      if (!bulkState.value.ids.contains(entry.id)) continue;
      final path = entry.filePath;
      if (path == null || path.isEmpty || !await _fileActions.exists(path)) {
        continue;
      }
      files.add(XFile(path));
    }
    if (files.isEmpty) {
      AppToast.info(AppCopy.text('ui9ed8952'));
      return;
    }
    await SharePlus.instance.share(ShareParams(files: files));
  }
}
