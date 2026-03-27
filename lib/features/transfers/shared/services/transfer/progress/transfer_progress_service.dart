import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';

/// Writes and reads a real-time progress node in RTDB so both the sender
/// and the recipient see live transfer progress during a friend transfer.
///
/// RTDB path: transfers/{senderUid}/{transferId}
///   { fileName, fileSize, progress, status, recipientUid, startedAt }
class TransferProgressService extends GetxService {
  final FirebaseDatabase _db;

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

  // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  // Sender side
  // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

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

  /// Throttled write â€” only hits RTDB when progress advanced â‰¥ 2%.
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

  // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  // Recipient side
  // â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  final Map<String, StreamSubscription> _subscriptions = {};

  /// Watch a sender's progress node.
  /// [onProgress] receives values 0.0â€“1.0.
  /// [onStatus] receives 'transferring' | 'done' | 'cancelled'.
  void watchProgress({
    required String senderUid,
    required String transferId,
    required void Function(double) onProgress,
    required void Function(String) onStatus,
    void Function(Object error)? onError,
  }) {
    cancelWatch(transferId);
    final path = 'transfers/$senderUid/$transferId';
    final ref = _db.ref(path);
    _subscriptions[transferId] = ref.onValue.listen((event) {
      final data = event.snapshot.value as Map?;
      if (data == null) return;
      final node = TransferProgressNode.fromMap(data);
      onProgress(node.progress);
      onStatus(node.status);
    }, onError: (Object error) {
      cancelWatch(transferId);
      _logReadError(path, error);
      onError?.call(error);
    }, cancelOnError: true);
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
