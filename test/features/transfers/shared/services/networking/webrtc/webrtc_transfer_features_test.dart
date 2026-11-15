import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/signaling/webrtc_signaling_models.dart';

Map<String, dynamic> _offer([Map<String, dynamic> extra = const {}]) => {
      'type': 'offer',
      'senderId': 'sender',
      'senderDeviceId': 'device',
      'transferId': 'session',
      'ts': 1,
      'sdp': 'sdp',
      'sdpType': 'offer',
      ...extra,
    };

void main() {
  test('transfer features round-trip through offer and answer signals', () {
    final features = parseWebRtcTransferFeatures(webRtcLocalTransferFeatures);
    expect(features, contains(webRtcFeatureTrailerHash));
    final offer = WebRTCOfferSignal(
      senderId: 'sender',
      senderDeviceId: 'device',
      transferId: 'session',
      timestamp: 1,
      sdp: 'sdp',
      sdpType: 'offer',
      transferFeatures: features,
    );
    final json = offer.toJson();
    expect(json['transferFeatures'], isA<String>());
    final parsed = WebRTCSignalMessage.fromMap(json) as WebRTCOfferSignal;
    expect(parsed.transferFeatures, features);
    final answer = WebRTCSignalMessage.fromMap({
      ..._offer({'transferFeatures': 'trailerHash, futureThing'}),
      'type': 'answer',
      'sdpType': 'answer',
    }) as WebRTCAnswerSignal;
    expect(answer.transferFeatures, {'trailerHash', 'futureThing'});
  });

  test('a peer that predates the field advertises nothing', () {
    final parsed = WebRTCSignalMessage.fromMap(_offer()) as WebRTCOfferSignal;
    expect(parsed.transferFeatures, isEmpty);
    expect(
        (WebRTCSignalMessage.fromMap(_offer({'transferFeatures': 7}))
                as WebRTCOfferSignal)
            .transferFeatures,
        isEmpty);
    final empty = WebRTCOfferSignal(
      senderId: 's',
      senderDeviceId: 'd',
      transferId: 't',
      timestamp: 1,
      sdp: 'sdp',
      sdpType: 'offer',
    );
    expect(empty.toJson().containsKey('transferFeatures'), isFalse);
  });
}
