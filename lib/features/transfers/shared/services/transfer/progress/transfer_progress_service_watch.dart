part of 'transfer_progress_service.dart';

extension TransferProgressServiceWatch on TransferProgressService {
  /// Watch a sender's progress node.
  /// [onProgress] receives values 0.0-1.0.
  /// [onStatus] receives 'transferring' | 'done' | 'cancelled'.
  void watchProgress({
    required String senderUid,
    required String transferId,
    required void Function(double) onProgress,
    required void Function(String) onStatus,
    void Function(Object error)? onError,
    Duration timeout = const Duration(seconds: 12),
  }) {
    cancelWatch(transferId);
    final path = 'transfers/$senderUid/$transferId';
    final ref = _db.ref(path);
    final session = TransferProgressWatchSession(
      timeout: timeout,
      onTimeout: () {
        final error = TimeoutException(
          'Timed out waiting for progress updates.',
          timeout,
        );
        _logReadError(path, error);
        cancelWatch(transferId);
        onError?.call(error);
      },
    )..start();
    _watchSessions[transferId] = session;
    _subscriptions[transferId] = ref.onValue.listen(
      (event) {
        final data = event.snapshot.value as Map?;
        if (data == null) {
          session.markActivity();
          return;
        }
        final node = TransferProgressNode.fromMap(data);
        session.markActivity();
        onProgress(node.progress);
        onStatus(node.status);
        if (_isTerminalWatchStatus(node.status)) {
          cancelWatch(transferId);
        }
      },
      onError: (Object error) {
        if (isPermissionDeniedReadError(error)) {
          _logReadError(path, error);
          cancelWatch(transferId);
          onError?.call(error);
          return;
        }

        _logReadError(path, error);
        session.noteSoftError();
      },
      cancelOnError: false,
    );
  }

  Stream<TransferProgressNode?> watchProgressNode({
    required String senderUid,
    required String transferId,
  }) {
    final path = 'transfers/$senderUid/$transferId';
    return _db.ref(path).onValue.map((event) {
      final data = event.snapshot.value as Map?;
      if (data == null) return null;
      return TransferProgressNode.fromMap(data);
    }).handleError((Object error, StackTrace stackTrace) {
      _logReadError(path, error);
    }, test: (dynamic error) => isPermissionDeniedReadError(error));
  }

  void cancelWatch(String transferId) {
    _watchSessions.remove(transferId)?.dispose();
    _subscriptions.remove(transferId)?.cancel();
  }

  bool _isTerminalWatchStatus(String status) {
    return status == TransferProgressStatus.done ||
        status == TransferProgressStatus.cancelled;
  }
}
