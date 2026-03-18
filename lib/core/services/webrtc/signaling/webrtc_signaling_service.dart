import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';

typedef SignalingCallback = void Function(Map<String, dynamic> data);

class WebRTCSignalingService {
  final FirebaseDatabase _db;
  final String _userId;
  StreamSubscription? _subscription;

  SignalingCallback? onOffer;
  SignalingCallback? onAnswer;
  SignalingCallback? onIceCandidate;

  WebRTCSignalingService(this._userId, {FirebaseDatabase? db})
      : _db = db ?? Get.find<FirebaseDatabase>();

  /// Purges all stale signals for this device, then starts listening for
  /// new signals written after [listen] is called.
  Future<void> listen(String deviceId) async {
    _subscription?.cancel();

    final ref = _db.ref('signaling/$_userId/$deviceId');
    Get.log(
        'WebRTC Signaling: Listening on signaling/$_userId/$deviceId for inbound messages');

    // Eagerly delete any leftover messages from previous sessions so they are
    // never processed. This is safe because each signal is only relevant for
    // one session and is deleted after processing anyway.
    try {
      await ref.remove();
    } catch (e) {
      Get.log('WebRTC Signaling: Could not purge stale signals: $e');
    }

    // Record a startup timestamp — any message written before this point
    // (in the rare race where a write sneaks in before our remove completes)
    // will be silently discarded and cleaned up.
    final startTime = DateTime.now().millisecondsSinceEpoch;

    _subscription = ref.onChildAdded.listen((event) {
      try {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        Get.log('WebRTC Signaling: Received ${data['type']}'
            ' transfer=${data['transferId']}'
            ' fromUser=${data['senderId']}'
            ' fromDevice=${data['senderDeviceId']}');

        // Ignore messages that pre-date this listening session.
        final ts = data['ts'] as int?;
        if (ts != null && ts < startTime) {
          event.snapshot.ref.remove().catchError((_) {});
          return;
        }

        // Security: drop messages with a missing or empty senderId —
        // the RTDB rule already enforces this at write time, but we add a
        // client-side guard for defence-in-depth.
        final senderId = data['senderId'];
        if (senderId == null || (senderId as String).trim().isEmpty) {
          Get.log('WebRTC Signaling: Dropping message with missing senderId');
          return;
        }

        final type = data['type'];
        switch (type) {
          case 'offer':
            onOffer?.call(data);
            break;
          case 'answer':
            onAnswer?.call(data);
            break;
          case 'candidate':
            onIceCandidate?.call(data);
            break;
        }
      } catch (e) {
        Get.log('WebRTC Signaling: Error handling message: $e');
      } finally {
        // Always try to remove — catch permission errors gracefully.
        event.snapshot.ref.remove().catchError((e) {
          Get.log('WebRTC Signaling: Could not delete signal: $e');
        });
      }
    }, onError: (e) {
      Get.log(
          'WebRTC Signaling: listen failed for signaling/$_userId/$deviceId: $e');
    });
  }

  Future<void> sendOffer(
      String targetUserId,
      String targetDeviceId,
      String senderDeviceId,
      String transferId,
      Map<String, dynamic> offerData) async {
    Get.log('WebRTC Signaling: Sending offer'
        ' transfer=$transferId'
        ' targetUser=$targetUserId'
        ' targetDevice=$targetDeviceId'
        ' senderDevice=$senderDeviceId');
    // Write to recipient's inbox
    await _db.ref('signaling/$targetUserId/$targetDeviceId').push().set({
      'type': 'offer',
      'senderId': _userId,
      'senderDeviceId': senderDeviceId,
      'transferId': transferId,
      'ts': DateTime.now().millisecondsSinceEpoch,
      ...offerData,
    });
  }

  Future<void> sendAnswer(
      String targetUserId,
      String targetDeviceId,
      String senderDeviceId,
      String transferId,
      Map<String, dynamic> answerData) async {
    Get.log('WebRTC Signaling: Sending answer'
        ' transfer=$transferId'
        ' targetUser=$targetUserId'
        ' targetDevice=$targetDeviceId'
        ' senderDevice=$senderDeviceId');
    await _db.ref('signaling/$targetUserId/$targetDeviceId').push().set({
      'type': 'answer',
      'senderId': _userId,
      'senderDeviceId': senderDeviceId,
      'transferId': transferId,
      'ts': DateTime.now().millisecondsSinceEpoch,
      ...answerData,
    });
  }

  Future<void> sendCandidate(
      String targetUserId,
      String targetDeviceId,
      String senderDeviceId,
      String transferId,
      Map<String, dynamic> candidateData) async {
    Get.log('WebRTC Signaling: Sending candidate'
        ' transfer=$transferId'
        ' targetUser=$targetUserId'
        ' targetDevice=$targetDeviceId'
        ' senderDevice=$senderDeviceId');
    await _db.ref('signaling/$targetUserId/$targetDeviceId').push().set({
      'type': 'candidate',
      'senderId': _userId,
      'senderDeviceId': senderDeviceId,
      'transferId': transferId,
      'ts': DateTime.now().millisecondsSinceEpoch,
      ...candidateData,
    });
  }

  void dispose() {
    _subscription?.cancel();
  }
}
