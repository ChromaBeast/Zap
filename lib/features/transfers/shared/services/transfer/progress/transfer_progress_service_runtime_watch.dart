part of 'transfer_progress_service.dart';

extension TransferProgressServiceRuntimeWatch on TransferProgressService {
  TransferProgressWatchHandle watchRuntime({
    required String senderUid,
    required String transferId,
    required void Function(TransferRuntimeSnapshot snapshot) onSnapshot,
    void Function(Object error)? onError,
    Duration timeout = const Duration(seconds: 120),
  }) {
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
        onError?.call(error);
      },
    )..start();

    var closed = false;
    late final StreamSubscription<DatabaseEvent> subscription;
    subscription = ref.onValue.listen(
      (event) {
        if (closed) return;
        final data = event.snapshot.value as Map?;
        if (data == null) {
          session.markActivity();
          return;
        }
        final runtime = TransferRuntimeSnapshot.fromMap(data);
        if (runtime.fileSize > 0) {
          _knownFileSizes[transferId] = runtime.fileSize;
        }
        session.markActivity();
        onSnapshot(runtime);
        if (_isTerminalRuntimeStage(runtime.stage)) {
          closed = true;
          session.dispose();
          unawaited(subscription.cancel());
        }
      },
      onError: (Object error) {
        if (closed) return;
        if (isPermissionDeniedReadError(error)) {
          _logReadError(path, error);
          closed = true;
          session.dispose();
          unawaited(subscription.cancel());
          onError?.call(error);
          return;
        }

        _logReadError(path, error);
        session.noteSoftError();
      },
      cancelOnError: false,
    );

    return TransferProgressWatchHandle._(
      cancelImpl: () async {
        closed = true;
        session.dispose();
        await subscription.cancel();
      },
    );
  }

  bool _isTerminalRuntimeStage(String stage) {
    return stage == TransferRuntimeStage.completed ||
        stage == TransferRuntimeStage.cancelled ||
        stage == TransferRuntimeStage.failed;
  }
}
