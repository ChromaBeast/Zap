import 'dart:async';

import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/progress/transfer_progress_helpers.dart';

part 'transfer_progress_service_watch.dart';

/// Writes and reads a real-time progress node in RTDB so both the sender
/// and the recipient see live transfer progress during a friend transfer.
///
/// RTDB path: transfers/{senderUid}/{transferId}
///   { fileName, fileSize, progress, status, recipientUid, startedAt }
class TransferProgressService extends GetxService {
  final FirebaseDatabase _db;
  final TransferProgressThrottleGate _throttleGate =
      TransferProgressThrottleGate();
  final Map<String, StreamSubscription> _subscriptions = {};
  final Map<String, TransferProgressWatchSession> _watchSessions = {};

  TransferProgressService({FirebaseDatabase? db})
      : _db = db ?? FirebaseDatabase.instance;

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

  /// Call once when the transfer starts.
  Future<void> createProgressNode({
    required String transferId,
    required String recipientUid,
    required String fileName,
    required int fileSize,
  }) async {
    final uid = Get.find<AuthService>().currentUser?.uid;
    if (uid == null) return;
    _throttleGate.reset(transferId);

    final node = TransferProgressNode(
      fileName: fileName,
      fileSize: fileSize,
      recipientUid: recipientUid,
      progress: 0.0,
      status: TransferProgressStatus.transferring,
    );

    await _db.ref('transfers/$uid/$transferId').set({
      ...node.toJson(),
      'startedAt': ServerValue.timestamp,
    });
  }

  /// Throttled write - only hits RTDB when progress advanced enough.
  Future<void> updateProgress(String transferId, double progress) async {
    final uid = Get.find<AuthService>().currentUser?.uid;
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
    await _db.ref('transfers/$uid/$transferId').update({
      'progress': progress,
      'status': progress >= 1.0
          ? TransferProgressStatus.done
          : TransferProgressStatus.transferring,
    });
    if (progress >= 1.0) {
      _throttleGate.clear(transferId);
    }
  }

  /// Mark as cancelled and clean up.
  Future<void> markCancelled(String transferId) async {
    final uid = Get.find<AuthService>().currentUser?.uid;
    if (uid == null) return;
    await _db.ref('transfers/$uid/$transferId').update({
      'status': TransferProgressStatus.cancelled,
    });
    _throttleGate.clear(transferId);
    _scheduleCleanup(uid, transferId);
    cancelWatch(transferId);
  }

  /// Mark as done and schedule node removal.
  Future<void> markDone(String transferId) async {
    final uid = Get.find<AuthService>().currentUser?.uid;
    if (uid == null) return;
    await _db
        .ref('transfers/$uid/$transferId')
        .update({'progress': 1.0, 'status': TransferProgressStatus.done});
    _throttleGate.clear(transferId);
    _scheduleCleanup(uid, transferId);
    cancelWatch(transferId);
  }

  void _scheduleCleanup(String uid, String transferId) {
    Future.delayed(const Duration(seconds: 30), () {
      _db.ref('transfers/$uid/$transferId').remove();
    });
  }

  @override
  void onClose() {
    for (final sub in _subscriptions.values) {
      sub.cancel();
    }
    for (final session in _watchSessions.values) {
      session.dispose();
    }
    super.onClose();
  }
}
