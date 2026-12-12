import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/signaling/webrtc_signaling_models.dart';

void main() {
  group('WebRTC offer/answer compatibility', () {
    test('round-trips batching support on updated peers', () {
      final offer = WebRTCOfferSignal(
        senderId: 'user-1',
        senderDeviceId: 'device-1',
        transferId: 'transfer-1',
        timestamp: 123,
        sdp: 'offer-sdp',
        sdpType: 'offer',
        supportsCandidateBatching: true,
        supportsNegotiatedDc: true,
      );
      final answer = WebRTCAnswerSignal(
        senderId: 'user-2',
        senderDeviceId: 'device-2',
        transferId: 'transfer-1',
        timestamp: 124,
        sdp: 'answer-sdp',
        sdpType: 'answer',
        supportsCandidateBatching: true,
        supportsNegotiatedDc: true,
      );

      final parsedOffer = WebRTCSignalMessage.fromMap(offer.toJson());
      final parsedAnswer = WebRTCSignalMessage.fromMap(answer.toJson());

      expect(parsedOffer, isA<WebRTCOfferSignal>());
      expect(parsedAnswer, isA<WebRTCAnswerSignal>());
      expect(
        (parsedOffer as WebRTCOfferSignal).supportsCandidateBatching,
        isTrue,
      );
      expect(
        parsedOffer.supportsNegotiatedDc,
        isTrue,
      );
      expect(
        (parsedAnswer as WebRTCAnswerSignal).supportsCandidateBatching,
        isTrue,
      );
      expect(
        parsedAnswer.supportsNegotiatedDc,
        isTrue,
      );
    });

    test(
        'defaults batching and negotiated dc support to false for older payloads',
        () {
      final parsedOffer = WebRTCSignalMessage.fromMap({
        'type': 'offer',
        'senderId': 'user-1',
        'senderDeviceId': 'device-1',
        'transferId': 'transfer-1',
        'ts': 123,
        'sdp': 'offer-sdp',
        'sdpType': 'offer',
      });
      final parsedAnswer = WebRTCSignalMessage.fromMap({
        'type': 'answer',
        'senderId': 'user-2',
        'senderDeviceId': 'device-2',
        'transferId': 'transfer-1',
        'ts': 124,
        'sdp': 'answer-sdp',
        'sdpType': 'answer',
      });

      expect(
        (parsedOffer as WebRTCOfferSignal).supportsCandidateBatching,
        isFalse,
      );
      expect(
        parsedOffer.supportsNegotiatedDc,
        isFalse,
      );
      expect(
        (parsedAnswer as WebRTCAnswerSignal).supportsCandidateBatching,
        isFalse,
      );
      expect(
        parsedAnswer.supportsNegotiatedDc,
        isFalse,
      );
    });
  });

  group('WebRTCIceCandidateBatchSignal', () {
    test('serializes and parses candidate batches', () {
      final signal = WebRTCIceCandidateBatchSignal(
        senderId: 'user-1',
        senderDeviceId: 'device-1',
        transferId: 'transfer-1',
        timestamp: 123,
        candidates: const [
          WebRTCIceCandidateSignal(
            senderId: 'user-1',
            senderDeviceId: 'device-1',
            transferId: 'transfer-1',
            timestamp: 123,
            candidate: 'candidate:1 1 udp 1 10.0.0.1 123 typ host',
            sdpMid: 'data',
            sdpMLineIndex: 0,
          ),
          WebRTCIceCandidateSignal(
            senderId: 'user-1',
            senderDeviceId: 'device-1',
            transferId: 'transfer-1',
            timestamp: 124,
            candidate: 'candidate:2 1 udp 1 203.0.113.1 456 typ srflx',
            sdpMid: 'data',
            sdpMLineIndex: 0,
          ),
        ],
      );

      final parsed = WebRTCSignalMessage.fromMap(signal.toJson());

      expect(parsed, isA<WebRTCIceCandidateBatchSignal>());
      final batch = parsed as WebRTCIceCandidateBatchSignal;
      expect(batch.candidates, hasLength(2));
      expect(batch.candidates.first.candidate, contains('10.0.0.1'));
      expect(batch.candidates.last.candidate, contains('203.0.113.1'));
      expect(batch.candidates.first.transferId, 'transfer-1');
      expect(batch.candidates.last.senderDeviceId, 'device-1');
    });
  });
}
