part of 'history_feature_state.dart';

extension HistoryFeatureStateActivity on HistoryFeatureState {
  List<HistoryActivityPreviewEntry> recentActivityEntries({int limit = 5}) {
    if (limit <= 0) return const [];

    final source = recentTerminalHistory;
    if (source.isEmpty) return const [];

    final consumedIds = <String>{};
    final entries = <HistoryActivityPreviewEntry>[];

    for (final item in source) {
      if (consumedIds.contains(item.id)) continue;

      final metadata = metadataFor(item);
      final batchId = metadata?.batchId;
      final batchItems = batchId == null
          ? <TransferHistoryTableData>[item]
          : entriesForBatch(batchId, source: recentTerminalHistory);

      if (batchId != null && batchItems.length > 1) {
        entries.add(
          HistoryActivityPreviewEntry(
            items: batchItems,
            metadata: metadata,
          ),
        );
        consumedIds.addAll(batchItems.map((entry) => entry.id));
      } else {
        entries.add(
          HistoryActivityPreviewEntry(
            items: [item],
            metadata: metadata,
          ),
        );
        consumedIds.add(item.id);
      }

      if (entries.length >= limit) break;
    }

    return entries;
  }

  Future<void> openEntry(TransferHistoryTableData item) async {
    if (!await _hasFile(item)) {
      AppToast.info(AppCopy.text('uia8594442'));
      return;
    }
    final metadata = metadataFor(item);
    if (metadata != null && metadata.contentKind != ShareContentKind.file) {
      await Zap.dialog<void>(AlertDialog(
          title: Text(item.fileName),
          content: SizedBox(
              width: 480,
              child: ShareContentPreview(
                  path: item.filePath!, kind: metadata.contentKind)),
          actions: [
            TextButton(
                onPressed: () => Zap.back(),
                child: Text(AppCopy.text('uicd86acc3')))
          ]));
      return;
    }
    if (!await _fileActions.openPath(item.filePath!)) {
      AppToast.info(AppCopy.text('uibd78d3a1'));
    }
  }

  Future<void> revealEntry(TransferHistoryTableData item) async {
    if (!await _hasFile(item)) {
      AppToast.info(AppCopy.text('uia8594442'));
      return;
    }
    if (!await _fileActions.revealPath(item.filePath!)) {
      AppToast.info(AppCopy.text('ui7607c754'));
    }
  }

  TransferHistoryMetadata? metadataFor(TransferHistoryTableData item) {
    return _metadataService.metadataForHistory(item.id);
  }

  List<TransferHistoryTableData> entriesForBatch(
    String? batchId, {
    Iterable<TransferHistoryTableData>? source,
  }) {
    if (batchId == null || batchId.isEmpty) return const [];
    final ids = _metadataService
        .metadataForBatch(batchId)
        .map((metadata) => metadata.historyId)
        .toSet();
    final items =
        (source ?? history).where((item) => ids.contains(item.id)).toList();
    items.sort((left, right) => left.timestamp.compareTo(right.timestamp));
    return items;
  }
}
