import 'dart:async';
import 'package:firebase_database/firebase_database.dart';

typedef SignalingCallback = void Function(Map<String, dynamic> data);

class WebRTCSignalingService {
  final FirebaseDatabase _db = FirebaseDatabase.instance;
  final String _currentUserId;
  StreamSubscription? _subscription;

  SignalingCallback? onOffer;
  SignalingCallback? onAnswer;
  SignalingCallback? onIceCandidate;

  WebRTCSignalingService(this._currentUserId);

  void listen() {
    _subscription = _db.ref('signaling/$_currentUserId').onChildAdded.listen((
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
      // Remove handled signal to keep clean
      event.snapshot.ref.remove();
    });
  }

  Future<void> sendOffer(String peerId, Map<String, dynamic> offerData) async {
    await _db.ref('signaling/$peerId').push().set({
      'type': 'offer',
      'senderId': _currentUserId,
      ...offerData,
    });
  }

  Future<void> sendAnswer(
    String peerId,
    Map<String, dynamic> answerData,
  ) async {
    await _db.ref('signaling/$peerId').push().set({
      'type': 'answer',
      'senderId': _currentUserId,
      ...answerData,
    });
  }

  Future<void> sendCandidate(
    String peerId,
    Map<String, dynamic> candidateData,
  ) async {
    await _db.ref('signaling/$peerId').push().set({
      'type': 'candidate',
      'senderId': _currentUserId,
      ...candidateData,
    });
  }

  void dispose() {
    _subscription?.cancel();
  }
}
