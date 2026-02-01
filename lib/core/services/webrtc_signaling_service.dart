import 'dart:async';
import 'package:firebase_database/firebase_database.dart';

typedef SignalingCallback = void Function(Map<String, dynamic> data);

class WebRTCSignalingService {
  final FirebaseDatabase _db = FirebaseDatabase.instance;
  final String _userId;
  StreamSubscription? _subscription;

  SignalingCallback? onOffer;
  SignalingCallback? onAnswer;
  SignalingCallback? onIceCandidate;

  WebRTCSignalingService(this._userId);

  void listen(String deviceId) {
    _subscription?.cancel();
    _subscription =
        _db.ref('signaling/$_userId/$deviceId').onChildAdded.listen((
      event,
    ) {
      final data = Map<String, dynamic>.from(event.snapshot.value as Map);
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
      // Remove handled signal
      event.snapshot.ref.remove();
    });
  }

  Future<void> sendOffer(String targetDeviceId, String senderDeviceId,
      Map<String, dynamic> offerData) async {
    await _db.ref('signaling/$_userId/$targetDeviceId').push().set({
      'type': 'offer',
      'senderId': _userId,
      'senderDeviceId': senderDeviceId,
      ...offerData,
    });
  }

  Future<void> sendAnswer(String targetDeviceId, String senderDeviceId,
      Map<String, dynamic> answerData) async {
    await _db.ref('signaling/$_userId/$targetDeviceId').push().set({
      'type': 'answer',
      'senderId': _userId,
      'senderDeviceId': senderDeviceId,
      ...answerData,
    });
  }

  Future<void> sendCandidate(String targetDeviceId, String senderDeviceId,
      Map<String, dynamic> candidateData) async {
    await _db.ref('signaling/$_userId/$targetDeviceId').push().set({
      'type': 'candidate',
      'senderId': _userId,
      'senderDeviceId': senderDeviceId,
      ...candidateData,
    });
  }

  void dispose() {
    _subscription?.cancel();
  }
}
