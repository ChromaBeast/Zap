import 'dart:async';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';

import 'package:firebase_database/firebase_database.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/progress/transfer_progress_helpers.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_service.dart';
import 'package:zap/shared/services/device/foreground_service_manager.dart';

part 'transfer_progress_service_watch.dart';
part 'transfer_progress_service_lifecycle.dart';
part 'transfer_progress_service_lifecycle_receiver.dart';
part 'transfer_progress_service_runtime_watch.dart';
part 'transfer_progress_service_runtime_persistence.dart';

/// Maintains the canonical transfer runtime record in RTDB so both the sender
/// and the receiver render the same stage and progress.
class TransferProgressService extends AppResource {
  static const Duration defaultTerminalRetention = Duration(minutes: 2);

  /// Failed rows stay longer than finished ones: the user may have been away
  /// and still needs to see what failed and act on it.
  static const Duration failedTerminalRetention = Duration(minutes: 15);

  /// How long a finished row in [phase] stays in the active list.
  static Duration terminalRetentionFor(TransferUiPhase? phase) =>
      phase == TransferUiPhase.failed
          ? failedTerminalRetention
          : defaultTerminalRetention;

  final FirebaseDatabase _db;
  TransferSessionService? _sessionService;
  AuthService? _authService;
  final TransferProgressThrottleGate _throttleGate =
      TransferProgressThrottleGate();

  /// Exposed so callers (e.g. UI mixins) can query UI-update cadence
  /// without duplicating gate state.
  TransferProgressThrottleGate get throttleGate => _throttleGate;
  final Map<String, int> _knownFileSizes = {};
  final Map<String, StreamController<TransferProgressSnapshot>>
      _snapshotControllers = {};
  final Map<String, TransferProgressWindowSampler> _snapshotSamplers = {};
  final Map<String, int> _lastSnapshotEmitMs = {};
  final Set<String> _activeTransferIds = {};
  final Map<String, Timer> _cleanupTimers = {};

  void _markTransferActive(String transferId) {
    if (!_activeTransferIds.add(transferId)) return;
    unawaited(ForegroundServiceManager.start(
        transferId: 'progress:$transferId',
        onInterrupted: (reason) {
          if (Zap.isRegistered<WebRTCManager>()) {
            unawaited(Zap.find<WebRTCManager>().cancelActiveTransfer(
                transferId: transferId, actor: 'system', reason: reason));
          }
          unawaited(markFailed(transferId, reason));
        }));
  }

  void _markTransferInactive(String transferId) {
    _activeTransferIds.remove(transferId);
    unawaited(
        ForegroundServiceManager.stop(transferId: 'progress:$transferId'));
  }

  TransferProgressService({
    FirebaseDatabase? db,
    TransferSessionService? sessionService,
    AuthService? authService,
  })  : _db = db ?? FirebaseDatabase.instance,
        _sessionService = sessionService,
        _authService = authService;

  TransferSessionService get _transferSessionService =>
      _sessionService ??= Zap.find<TransferSessionService>();

  AuthService get _resolvedAuthService =>
      _authService ??= Zap.find<AuthService>();

  bool isPermissionDeniedReadError(Object error) {
    final message = error.toString().toLowerCase();
    return message.contains('permission-denied') ||
        message.contains('permission denied') ||
        message.contains('permission_denied');
  }

  void _logReadError(String path, Object error) {
    final qualifier =
        isPermissionDeniedReadError(error) ? 'permission denied' : 'failed';
    Zap.log('TransferProgress: read $qualifier for $path: $error');
  }

  Future<void> createProgressNode({
    required String transferId,
    required String recipientUid,
    required String fileName,
    required int fileSize,
    String routeKind = TransferRouteKind.unknown,
    String connectionSubtype = TransferConnectionSubtype.unknown,
    bool fallbackUsed = false,
    List<String> fallbackChain = const <String>[],
    int? setupLatencyMs,
    String authorizationMode = TransferAuthorizationMode.unknown,
    String verificationState = TransferIdentityVerificationState.unknown,
    String? verificationDetail,
    String encryptionMode = TransferEncryptionMode.unknown,
    String? tuningProfile,
  }) async {
    final uid = _resolvedAuthService.currentUser?.uid;
    if (uid == null) return;
    _cancelScheduledCleanup(transferId);
    _throttleGate.reset(transferId);
    _knownFileSizes[transferId] = fileSize;
    _snapshotSamplers[transferId]?.reset();
    _lastSnapshotEmitMs.remove(transferId);

    final node = TransferRuntimeSnapshot(
      fileName: fileName,
      fileSize: fileSize,
      recipientUid: recipientUid,
      progress: 0.0,
      status: TransferProgressStatus.pending,
      stage: TransferRuntimeStage.pending,
      startedAt: null,
      updatedAt: null,
      bytesTransferred: 0,
      totalBytes: fileSize,
      senderState: TransferRuntimeEndpointState.pending,
      receiverState: TransferRuntimeEndpointState.pending,
      routeKind: routeKind,
      connectionSubtype: connectionSubtype,
      fallbackUsed: fallbackUsed,
      fallbackChain: fallbackChain,
      setupLatencyMs: setupLatencyMs,
      authorizationMode: authorizationMode,
      identityVerificationState: verificationState,
      verificationDetail: verificationDetail,
      encryptionMode: encryptionMode,
      tuningProfile: tuningProfile ?? TransferTuningProfile.unknown,
    );

    await _db.ref('transfers/$uid/$transferId').set({
      ...node.toJson(),
      'startedAt': ServerValue.timestamp,
      'updatedAt': ServerValue.timestamp,
    });
    _scheduleSessionKeepAlive(transferId);
  }

  @override
  void onClose() {
    _knownFileSizes.clear();
    _snapshotSamplers.clear();
    _lastSnapshotEmitMs.clear();
    for (final timer in _cleanupTimers.values) {
      timer.cancel();
    }
    _cleanupTimers.clear();
    for (final id in _activeTransferIds.toList()) {
      _markTransferInactive(id);
    }
    for (final controller in _snapshotControllers.values) {
      unawaited(controller.close());
    }
    _snapshotControllers.clear();
    super.onClose();
  }

  Stream<TransferProgressSnapshot> watchProgressSnapshots(String transferId) {
    return _snapshotControllerFor(transferId).stream;
  }

  TransferProgressSnapshot recordProgressSnapshot({
    required String transferId,
    required int transferredBytes,
    required int totalBytes,
    Duration currentWindow = const Duration(milliseconds: 250),
    Duration averageWindow = const Duration(seconds: 5),
    int? nowMs,
    int? rttMs,
  }) {
    final sampler = _snapshotSamplers.putIfAbsent(
      transferId,
      () => TransferProgressWindowSampler(
        currentWindow: currentWindow,
        averageWindow: averageWindow,
      ),
    );
    final timestampMs = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    final snapshot = sampler.record(
      transferredBytes: transferredBytes,
      totalBytes: totalBytes,
      nowMs: timestampMs,
      rttMs: rttMs,
    );
    final lastEmit = _lastSnapshotEmitMs[transferId] ?? 0;
    final shouldEmit = snapshot.transferredBytes >= snapshot.totalBytes ||
        timestampMs - lastEmit >= currentWindow.inMilliseconds;
    if (shouldEmit) {
      _lastSnapshotEmitMs[transferId] = timestampMs;
      final controller = _snapshotControllers[transferId];
      if (controller != null && !controller.isClosed) {
        try {
          controller.add(snapshot);
        } catch (error) {
          Zap.log('TransferProgress: error adding snapshot to stream: $error');
        }
      }
    }
    return snapshot;
  }

  void clearProgressSnapshot(String transferId) {
    _snapshotSamplers.remove(transferId);
    _lastSnapshotEmitMs.remove(transferId);
    final controller = _snapshotControllers.remove(transferId);
    if (controller != null && !controller.isClosed) {
      unawaited(controller.close());
    }
  }

  StreamController<TransferProgressSnapshot> _snapshotControllerFor(
    String transferId,
  ) {
    return _snapshotControllers.putIfAbsent(
      transferId,
      () => StreamController<TransferProgressSnapshot>.broadcast(),
    );
  }
}

class TransferProgressWatchHandle {
  TransferProgressWatchHandle._({
    required Future<void> Function() cancelImpl,
  }) : _cancelImpl = cancelImpl;

  final Future<void> Function() _cancelImpl;

  Future<void> cancel() => _cancelImpl();
}
