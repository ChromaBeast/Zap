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

  void listen(String deviceId) {
    _subscription?.cancel();
    _subscription =
        _db.ref('signaling/$_userId/$deviceId').onChildAdded.listen((event) {
      try {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);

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
    });
  }


  Future<void> sendOffer(
      String targetUserId,
      String targetDeviceId,
      String senderDeviceId,
      String transferId,
      Map<String, dynamic> offerData) async {
    // Write to recipient's inbox
    await _db.ref('signaling/$targetUserId/$targetDeviceId').push().set({
      'type': 'offer',
      'senderId': _userId,
      'senderDeviceId': senderDeviceId,
      'transferId': transferId,
      ...offerData,
    });
  }

  Future<void> sendAnswer(
      String targetUserId,
      String targetDeviceId,
      String senderDeviceId,
      String transferId,
      Map<String, dynamic> answerData) async {
    await _db.ref('signaling/$targetUserId/$targetDeviceId').push().set({
      'type': 'answer',
      'senderId': _userId,
      'senderDeviceId': senderDeviceId,
      'transferId': transferId,
      ...answerData,
    });
  }

  Future<void> sendCandidate(
      String targetUserId,
      String targetDeviceId,
      String senderDeviceId,
      String transferId,
      Map<String, dynamic> candidateData) async {
    await _db.ref('signaling/$targetUserId/$targetDeviceId').push().set({
      'type': 'candidate',
      'senderId': _userId,
      'senderDeviceId': senderDeviceId,
      'transferId': transferId,
      ...candidateData,
    });
  }

  void dispose() {
    _subscription?.cancel();
  }
}
