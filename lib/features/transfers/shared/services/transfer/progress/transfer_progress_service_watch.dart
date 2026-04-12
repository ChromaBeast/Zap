part of 'transfer_progress_service.dart';

extension TransferProgressServiceWatch on TransferProgressService {
  TransferProgressWatchHandle watchProgress({
    required String senderUid,
    required String transferId,
    required void Function(double) onProgress,
    required void Function(String) onStatus,
    void Function(Object error)? onError,
    Duration timeout = const Duration(seconds: 12),
  }) {
    TransferProgressWatchHandle? handle;
    handle = watchRuntime(
      senderUid: senderUid,
      transferId: transferId,
      timeout: timeout,
      onSnapshot: (runtime) {
        onProgress(runtime.progress);
        onStatus(runtime.status);
        if (runtime.status == TransferProgressStatus.done ||
            runtime.status == TransferProgressStatus.cancelled ||
            runtime.status == TransferProgressStatus.failed) {
          unawaited(handle?.cancel() ?? Future<void>.value());
        }
      },
      onError: onError,
    );
    return handle;
  }

  Stream<TransferProgressNode?> watchProgressNode({
    required String senderUid,
    required String transferId,
  }) {
    final path = 'transfers/$senderUid/$transferId';
    return _db.ref(path).onValue.map((event) {
      final data = event.snapshot.value as Map?;
      if (data == null) return null;
      return TransferRuntimeSnapshot.fromMap(data).toProgressNode();
    }).handleError((Object error, StackTrace stackTrace) {
      _logReadError(path, error);
    }, test: (dynamic error) => isPermissionDeniedReadError(error));
  }
}
