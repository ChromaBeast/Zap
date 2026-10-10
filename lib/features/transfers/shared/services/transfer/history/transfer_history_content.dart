part of 'transfer_history_metadata_service.dart';

final Expando<Future<void>> _historyWrites = Expando<Future<void>>();

extension TransferHistoryContent on TransferHistoryMetadataService {
  Future<void> get _pendingContentWrite =>
      _historyWrites[this] ?? Future<void>.value();
  set _pendingContentWrite(Future<void> value) => _historyWrites[this] = value;
  Future<void> flush() => _pendingContentWrite;
  bool sourceReferencedElsewhere(String? source, String excludingId) =>
      source != null &&
      _entryMetadata.entries.any((entry) =>
          entry.key != excludingId && entry.value.sourcePath == source);
  void stageContentKind(String transferId, ShareContentKind kind) {
    if (kind == ShareContentKind.file) return;
    final current = _stagedMetadata[transferId] ??
        TransferHistoryMetadata(historyId: transferId, transferId: transferId);
    stageTransfer(current.copyWith(contentKind: kind));
  }

  ShareContentKind contentKindForPath(String path) {
    for (final entry in [..._entryMetadata.values, ..._stagedMetadata.values]) {
      if (entry.savedPath == path || entry.sourcePath == path) {
        return entry.contentKind;
      }
    }
    return ShareContentKind.file;
  }
}
