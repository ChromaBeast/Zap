import 'dart:async';

import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/progress/transfer_progress_helpers.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_service.dart';

part 'transfer_progress_service_watch.dart';

/// Maintains the canonical transfer runtime record in RTDB so both the sender
/// and the receiver render the same stage and progress.
class TransferProgressService extends GetxService {
  static const Duration defaultTerminalRetention = Duration(minutes: 2);

  final FirebaseDatabase _db;
  TransferSessionService? _sessionService;
  AuthService? _authService;
  final TransferProgressThrottleGate _throttleGate =
      TransferProgressThrottleGate();
  final Map<String, int> _knownFileSizes = {};

  TransferProgressService({
    FirebaseDatabase? db,
    TransferSessionService? sessionService,
    AuthService? authService,
  })  : _db = db ?? FirebaseDatabase.instance,
        _sessionService = sessionService,
        _authService = authService;

  TransferSessionService get _transferSessionService =>
      _sessionService ??= Get.find<TransferSessionService>();

  AuthService get _resolvedAuthService =>
      _authService ??= Get.find<AuthService>();

  bool isPermissionDeniedReadError(Object error) {
    final message = error.toString().toLowerCase();
    return message.contains('permission-denied') ||
        message.contains('permission denied') ||
        message.contains('permission_denied');
  }

  void _logReadError(String path, Object error) {
    final qualifier =
        isPermissionDeniedReadError(error) ? 'permission denied' : 'failed';
    Get.log('TransferProgress: read $qualifier for $path: $error');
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
    _throttleGate.reset(transferId);
    _knownFileSizes[transferId] = fileSize;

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

  Future<void> markAccepted(String transferId) {
    return _updateOwnRuntime(transferId, {
      'stage': TransferRuntimeStage.accepted,
      'status': TransferProgressStatus.pending,
      'senderState': TransferRuntimeEndpointState.accepted,
      'updatedAt': ServerValue.timestamp,
    });
  }

  Future<void> markConnecting(
    String transferId, {
    String? routeKind,
    String? connectionSubtype,
    bool? fallbackUsed,
    List<String>? fallbackChain,
    int? setupLatencyMs,
    String? authorizationMode,
    String? verificationState,
    String? verificationDetail,
    String? encryptionMode,
    String? tuningProfile,
  }) {
    return _updateOwnRuntime(transferId, {
      'stage': TransferRuntimeStage.connecting,
      'status': TransferProgressStatus.pending,
      'senderState': TransferRuntimeEndpointState.connecting,
      if (routeKind != null) 'routeKind': routeKind,
      if (connectionSubtype != null) 'connectionSubtype': connectionSubtype,
      if (fallbackUsed != null) 'fallbackUsed': fallbackUsed,
      if (fallbackChain != null) 'fallbackChain': fallbackChain,
      if (setupLatencyMs != null) 'setupLatencyMs': setupLatencyMs,
      if (authorizationMode != null) 'authorizationMode': authorizationMode,
      if (verificationState != null)
        'identityVerificationState': verificationState,
      if (verificationDetail != null) 'verificationDetail': verificationDetail,
      if (encryptionMode != null) 'encryptionMode': encryptionMode,
      if (tuningProfile != null) 'tuningProfile': tuningProfile,
      'updatedAt': ServerValue.timestamp,
    });
  }

  Future<void> updateProgress(
    String transferId,
    double progress, {
    int? bytesTransferred,
    int? totalBytes,
    String? routeKind,
    String? connectionSubtype,
    bool? fallbackUsed,
    List<String>? fallbackChain,
    int? setupLatencyMs,
    double? averageThroughputKbps,
    String? authorizationMode,
    String? verificationState,
    String? verificationDetail,
    String? encryptionMode,
    String? tuningProfile,
  }) async {
    final uid = _resolvedAuthService.currentUser?.uid;
    if (uid == null) return;

    final now = DateTime.now().millisecondsSinceEpoch;
    if (!_throttleGate.shouldWrite(
      transferId,
      progress,
      nowMs: now,
    )) {
      return;
    }

    _throttleGate.recordWrite(
      transferId,
      progress,
      nowMs: now,
    );

    final resolvedTotalBytes =
        totalBytes ?? _knownFileSizes[transferId] ?? bytesTransferred ?? 0;
    final resolvedTransferred = bytesTransferred ??
        (resolvedTotalBytes <= 0 ? 0 : (resolvedTotalBytes * progress).round());

    await _db.ref('transfers/$uid/$transferId').update({
      'progress': progress >= 1.0 ? 0.99 : progress,
      'status': progress >= 1.0
          ? TransferProgressStatus.done
          : TransferProgressStatus.transferring,
      'stage': progress >= 1.0
          ? TransferRuntimeStage.finalizing
          : TransferRuntimeStage.transferring,
      'bytesTransferred': resolvedTransferred,
      'totalBytes': resolvedTotalBytes,
      if (routeKind != null) 'routeKind': routeKind,
      if (connectionSubtype != null) 'connectionSubtype': connectionSubtype,
      if (fallbackUsed != null) 'fallbackUsed': fallbackUsed,
      if (fallbackChain != null) 'fallbackChain': fallbackChain,
      if (setupLatencyMs != null) 'setupLatencyMs': setupLatencyMs,
      if (averageThroughputKbps != null)
        'averageThroughputKbps': averageThroughputKbps,
      if (authorizationMode != null) 'authorizationMode': authorizationMode,
      if (verificationState != null)
        'identityVerificationState': verificationState,
      if (verificationDetail != null) 'verificationDetail': verificationDetail,
      if (encryptionMode != null) 'encryptionMode': encryptionMode,
      if (tuningProfile != null) 'tuningProfile': tuningProfile,
      'senderState': progress >= 1.0
          ? TransferRuntimeEndpointState.finalizing
          : TransferRuntimeEndpointState.transferring,
      'updatedAt': ServerValue.timestamp,
    });
    _scheduleSessionKeepAlive(transferId);
    if (progress >= 1.0) {
      _throttleGate.clear(transferId);
      _transferSessionService.clearKeepAliveState(transferId);
    }
  }

  Future<void> markReceiverAccepted({
    required String senderUid,
    required String transferId,
  }) {
    return _updateRuntimeForSender(senderUid, transferId, {
      'receiverState': TransferRuntimeEndpointState.accepted,
      'stage': TransferRuntimeStage.accepted,
      'updatedAt': ServerValue.timestamp,
    });
  }

  Future<void> markReceiverReceiving({
    required String senderUid,
    required String transferId,
  }) {
    return _updateRuntimeForSender(senderUid, transferId, {
      'receiverState': TransferRuntimeEndpointState.transferring,
      'updatedAt': ServerValue.timestamp,
    });
  }

  Future<void> markReceiverFinalizing({
    required String senderUid,
    required String transferId,
  }) {
    return _updateRuntimeForSender(senderUid, transferId, {
      'progress': 0.99,
      'status': TransferProgressStatus.done,
      'stage': TransferRuntimeStage.finalizing,
      'receiverState': TransferRuntimeEndpointState.finalizing,
      'updatedAt': ServerValue.timestamp,
    });
  }

  Future<void> markDone(String transferId) async {
    final uid = _resolvedAuthService.currentUser?.uid;
    if (uid == null) return;
    await _markCompleted(
      senderUid: uid,
      transferId: transferId,
    );
    _throttleGate.clear(transferId);
    _transferSessionService.clearKeepAliveState(transferId);
    _scheduleCleanup(uid, transferId);
  }

  Future<void> markSkipped(
    String transferId, {
    String? detail,
  }) async {
    final uid = _resolvedAuthService.currentUser?.uid;
    if (uid == null) return;
    await _markCompleted(
      senderUid: uid,
      transferId: transferId,
      completionReason: 'skipped',
      terminalDetail: detail,
    );
    _throttleGate.clear(transferId);
    _transferSessionService.clearKeepAliveState(transferId);
    _scheduleCleanup(uid, transferId);
  }

  Future<void> markReceiverCompleted({
    required String senderUid,
    required String transferId,
  }) {
    return _markCompleted(senderUid: senderUid, transferId: transferId);
  }

  Future<void> markReceiverSkipped({
    required String senderUid,
    required String transferId,
    String? detail,
  }) {
    return _markCompleted(
      senderUid: senderUid,
      transferId: transferId,
      completionReason: 'skipped',
      terminalDetail: detail,
    );
  }

  Future<void> markCancelled(
    String transferId, {
    String actor = 'sender',
  }) async {
    final uid = _resolvedAuthService.currentUser?.uid;
    if (uid == null) return;
    await _markTerminalState(
      senderUid: uid,
      transferId: transferId,
      status: TransferProgressStatus.cancelled,
      stage: TransferRuntimeStage.cancelled,
      senderState: TransferRuntimeEndpointState.cancelled,
      receiverState: TransferRuntimeEndpointState.cancelled,
      cancelledBy: actor,
    );
    _throttleGate.clear(transferId);
    _transferSessionService.clearKeepAliveState(transferId);
    _scheduleCleanup(uid, transferId);
  }

  Future<void> markReceiverCancelled({
    required String senderUid,
    required String transferId,
    required String actor,
  }) {
    return _markTerminalState(
      senderUid: senderUid,
      transferId: transferId,
      status: TransferProgressStatus.cancelled,
      stage: TransferRuntimeStage.cancelled,
      senderState: TransferRuntimeEndpointState.cancelled,
      receiverState: TransferRuntimeEndpointState.cancelled,
      cancelledBy: actor,
    );
  }

  Future<void> markFailed(
    String transferId,
    String reason, {
    String actor = 'sender',
  }) async {
    final uid = _resolvedAuthService.currentUser?.uid;
    if (uid == null) return;
    await _markFailure(
      senderUid: uid,
      transferId: transferId,
      failureReason: reason,
      failedState: TransferRuntimeEndpointState.failed,
      cancelledBy: actor,
    );
    _throttleGate.clear(transferId);
    _transferSessionService.clearKeepAliveState(transferId);
    _scheduleCleanup(uid, transferId);
  }

  Future<void> markReceiverFailed({
    required String senderUid,
    required String transferId,
    required String reason,
  }) {
    return _markFailure(
      senderUid: senderUid,
      transferId: transferId,
      failureReason: reason,
      failedState: TransferRuntimeEndpointState.failed,
    );
  }

  TransferProgressWatchHandle watchRuntime({
    required String senderUid,
    required String transferId,
    required void Function(TransferRuntimeSnapshot snapshot) onSnapshot,
    void Function(Object error)? onError,
    Duration timeout = const Duration(seconds: 45),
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

  void _scheduleSessionKeepAlive(String transferId) {
    unawaited(_transferSessionService.keepAliveActiveSession(transferId));
  }

  void _scheduleCleanup(String uid, String transferId) {
    Future.delayed(defaultTerminalRetention, () {
      _db.ref('transfers/$uid/$transferId').remove();
    });
  }

  @override
  void onClose() {
    _knownFileSizes.clear();
    super.onClose();
  }

  Future<void> _updateOwnRuntime(
    String transferId,
    Map<String, Object?> data,
  ) async {
    final uid = _resolvedAuthService.currentUser?.uid;
    if (uid == null) return;
    await _db.ref('transfers/$uid/$transferId').update(data);
  }

  Future<void> _updateRuntimeForSender(
    String senderUid,
    String transferId,
    Map<String, Object?> data,
  ) {
    return _db
        .ref('transfers/$senderUid/$transferId')
        .update(Map<String, Object?>.from(data));
  }

  Future<void> _markCompleted({
    required String senderUid,
    required String transferId,
    String? completionReason,
    String? terminalDetail,
  }) {
    return _updateRuntimeForSender(senderUid, transferId, {
      'progress': 1.0,
      'status': TransferProgressStatus.done,
      'stage': TransferRuntimeStage.completed,
      'receiverState': TransferRuntimeEndpointState.completed,
      'senderState': TransferRuntimeEndpointState.completed,
      'completedAt': ServerValue.timestamp,
      if (completionReason != null) 'completionReason': completionReason,
      if (terminalDetail != null) 'terminalDetail': terminalDetail,
      'updatedAt': ServerValue.timestamp,
      'retentionUntil':
          DateTime.now().add(defaultTerminalRetention).millisecondsSinceEpoch,
    });
  }

  Future<void> _markFailure({
    required String senderUid,
    required String transferId,
    required String failureReason,
    required String failedState,
    String? cancelledBy,
  }) {
    return _updateRuntimeForSender(senderUid, transferId, {
      'status': TransferProgressStatus.failed,
      'stage': TransferRuntimeStage.failed,
      'receiverState': failedState,
      'failureReason': failureReason,
      if (cancelledBy != null) 'cancelledBy': cancelledBy,
      'updatedAt': ServerValue.timestamp,
      'retentionUntil':
          DateTime.now().add(defaultTerminalRetention).millisecondsSinceEpoch,
    });
  }

  Future<void> _markTerminalState({
    required String senderUid,
    required String transferId,
    required String status,
    required String stage,
    required String senderState,
    required String receiverState,
    String? cancelledBy,
  }) {
    return _updateRuntimeForSender(senderUid, transferId, {
      'status': status,
      'stage': stage,
      'senderState': senderState,
      'receiverState': receiverState,
      if (cancelledBy != null) 'cancelledBy': cancelledBy,
      'updatedAt': ServerValue.timestamp,
      'retentionUntil':
          DateTime.now().add(defaultTerminalRetention).millisecondsSinceEpoch,
    });
  }

  bool _isTerminalRuntimeStage(String stage) {
    return stage == TransferRuntimeStage.completed ||
        stage == TransferRuntimeStage.cancelled ||
        stage == TransferRuntimeStage.failed;
  }
}

class TransferProgressWatchHandle {
  TransferProgressWatchHandle._({
    required Future<void> Function() cancelImpl,
  }) : _cancelImpl = cancelImpl;

  final Future<void> Function() _cancelImpl;

  Future<void> cancel() => _cancelImpl();
}
