import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/services/auth/auth_service.dart';
import 'package:unishare_app/core/services/transfer/models/transfer_runtime_models.dart';

/// Writes and reads a real-time progress node in RTDB so both the sender
/// and the recipient see live transfer progress during a friend transfer.
///
/// RTDB path: transfers/{senderUid}/{transferId}
///   { fileName, fileSize, progress, status, recipientUid, startedAt }
class TransferProgressService extends GetxService {
  final FirebaseDatabase _db;

  TransferProgressService({FirebaseDatabase? db})
      : _db = db ?? FirebaseDatabase.instance;

  // ─────────────────────────────────────────
  // Sender side
  // ─────────────────────────────────────────

  int _lastWriteTimeMs = 0;
  double _lastWrittenProgress = -1.0;
  static const _writeThreshold = 0.01; // only push every 1%
  static const _minTimeBetweenWritesMs = 500; // max 2 writes per second

  /// Call once when the transfer starts.
  Future<void> createProgressNode({
    required String transferId,
    required String recipientUid,
    required String fileName,
    required int fileSize,
  }) async {
    final uid = Get.find<AuthService>().currentUser?.uid;
    if (uid == null) return;
    _lastWrittenProgress = -1.0;
    _lastWriteTimeMs = 0;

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

  /// Throttled write — only hits RTDB when progress advanced ≥ 2%.
  Future<void> updateProgress(String transferId, double progress) async {
    final now = DateTime.now().millisecondsSinceEpoch;

    if (progress < 1.0) {
      final timeSinceLastWrite = now - _lastWriteTimeMs;
      final progressDiff = progress - _lastWrittenProgress;

      if (progressDiff < _writeThreshold ||
          timeSinceLastWrite < _minTimeBetweenWritesMs) {
        return;
      }
    }

    _lastWrittenProgress = progress;
    _lastWriteTimeMs = now;

    final uid = Get.find<AuthService>().currentUser?.uid;
    if (uid == null) return;
    await _db.ref('transfers/$uid/$transferId').update({
      'progress': progress,
      'status': progress >= 1.0
          ? TransferProgressStatus.done
          : TransferProgressStatus.transferring,
    });
  }

  /// Mark as cancelled and clean up.
  Future<void> markCancelled(String transferId) async {
    final uid = Get.find<AuthService>().currentUser?.uid;
    if (uid == null) return;
    await _db.ref('transfers/$uid/$transferId').update({
      'status': TransferProgressStatus.cancelled,
    });
    _scheduleCleanup(uid, transferId);
  }

  /// Mark as done and schedule node removal.
  Future<void> markDone(String transferId) async {
    final uid = Get.find<AuthService>().currentUser?.uid;
    if (uid == null) return;
    await _db
        .ref('transfers/$uid/$transferId')
        .update({'progress': 1.0, 'status': TransferProgressStatus.done});
    _scheduleCleanup(uid, transferId);
  }

  void _scheduleCleanup(String uid, String transferId) {
    Future.delayed(const Duration(seconds: 30), () {
      _db.ref('transfers/$uid/$transferId').remove();
    });
  }

  // ─────────────────────────────────────────
  // Recipient side
  // ─────────────────────────────────────────

  final Map<String, StreamSubscription> _subscriptions = {};

  /// Watch a sender's progress node.
  /// [onProgress] receives values 0.0–1.0.
  /// [onStatus] receives 'transferring' | 'done' | 'cancelled'.
  void watchProgress({
    required String senderUid,
    required String transferId,
    required void Function(double) onProgress,
    required void Function(String) onStatus,
  }) {
    cancelWatch(transferId);
    final ref = _db.ref('transfers/$senderUid/$transferId');
    _subscriptions[transferId] = ref.onValue.listen((event) {
      final data = event.snapshot.value as Map?;
      if (data == null) return;
      final node = TransferProgressNode.fromMap(data);
      onProgress(node.progress);
      onStatus(node.status);
    }, onError: (e) {
      Get.log(
          'TransferProgress: listen failed for transfers/$senderUid/$transferId: $e');
    });
  }

  Stream<TransferProgressNode?> watchProgressNode({
    required String senderUid,
    required String transferId,
  }) {
    return _db.ref('transfers/$senderUid/$transferId').onValue.map((event) {
      final data = event.snapshot.value as Map?;
      if (data == null) return null;
      return TransferProgressNode.fromMap(data);
    });
  }

  void cancelWatch(String transferId) {
    _subscriptions.remove(transferId)?.cancel();
  }

  @override
  void onClose() {
    for (final sub in _subscriptions.values) {
      sub.cancel();
    }
    super.onClose();
  }
}
