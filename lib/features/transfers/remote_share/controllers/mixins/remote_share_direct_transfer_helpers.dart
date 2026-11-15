part of '../remote_share_workflow.dart';

class _DirectTransferBatchEntry {
  final ShareableFile file;
  final String transferId;
  String? checksumSha256;
  Future<String?>? checksumFuture;

  _DirectTransferBatchEntry({
    required this.file,
    required this.transferId,
  });
}

bool _shouldSkipDirectTransferChecksum(
  _RemoteShareStateMixin controller, {
  required String targetUid,
  required bool sameLocalNetwork,
}) {
  final myUid = controller._authService.currentUser?.uid;
  return sameLocalNetwork && myUid != null && myUid == targetUid;
}

/// Hashes [entry] in the background. A value that lands before its send starts
/// is recorded so the metadata can carry it directly.
void _primeDirectTransferChecksum(_DirectTransferBatchEntry entry) {
  if (entry.checksumFuture != null) return;
  final future = TransferChecksum.sha256ForShareableFile(entry.file);
  entry.checksumFuture = future;
  future.then(
    (checksum) => entry.checksumSha256 ??= checksum,
    onError: (Object _) => null,
  );
}

Future<String?> _resolveDirectTransferChecksum(
  _DirectTransferBatchEntry entry,
) async {
  final existing = entry.checksumSha256;
  if (existing != null && existing.isNotEmpty) {
    return existing;
  }
  final checksum =
      await (entry.checksumFuture ??= TransferChecksum.sha256ForShareableFile(
    entry.file,
  ));
  entry.checksumSha256 = checksum;
  return checksum;
}

Stream<List<int>> _createDirectTransferStream(
  _DirectTransferBatchEntry entry,
  int offset,
) {
  return entry.file.openRead(offset);
}

Future<void> _handleBatchSingleEntryFileError({
  required _RemoteShareStateMixin controller,
  required _DirectTransferBatchRuntime runtime,
  required _DirectTransferBatchEntry entry,
  required Object error,
}) async {
  final message =
      error is FileSystemException ? error.message : error.toString();
  runtime.remainingIds.remove(entry.transferId);
  await controller._progressService.markFailed(
    entry.transferId,
    'File unreadable: $message',
  );
  controller._updateTransfer(
    entry.transferId,
    status: 'Unreadable file',
    progress: 0.0,
    detail: message,
    phase: TransferUiPhase.failed,
  );
  controller._telemetry.end(
    entry.transferId,
    'failed',
    data: {'detail': message, 'reason': 'file_io_error'},
  );
  if (Zap.isRegistered<NotificationService>()) {
    await Zap.find<NotificationService>().failTransferNotification(
      transferId: entry.transferId,
      fileName: entry.file.name,
      isDownload: false,
      status: 'Could not read file',
      detail: message,
    );
  }
  controller._scheduleTransferCleanup(entry.transferId);
  if (controller._currentTransferId == entry.transferId) {
    controller._currentTransferId = null;
  }
  AppToast.error(AppCopy.text('ui24e3c7be', [(entry.file.name).toString()]));
}
