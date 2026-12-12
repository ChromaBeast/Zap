import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/signaling/webrtc_incoming_candidate_router.dart';

void main() {
  group('WebRTCIncomingCandidateRouter', () {
    test('snapshots and restores queued candidates in order', () {
      final first = RTCIceCandidate(
        'candidate:1 1 udp 1 127.0.0.1 9 typ host',
        'audio',
        0,
      );
      final second = RTCIceCandidate(
        'candidate:2 1 udp 1 10.0.0.1 9 typ host',
        'audio',
        0,
      );

      final snapshot = WebRTCIncomingCandidateRouter.snapshotQueuedCandidates(
        [first, second],
      );
      final restored = <RTCIceCandidate>[];

      WebRTCIncomingCandidateRouter.restoreQueuedCandidates(
        restored,
        snapshot,
      );

      expect(restored, hasLength(2));
      expect(identical(restored[0], first), isTrue);
      expect(identical(restored[1], second), isTrue);
    });

    test('buffers pending-offer candidates before any session routing', () {
      final disposition = WebRTCIncomingCandidateRouter.decide(
        const WebRTCIncomingCandidateState(
          transferId: 'transfer-a',
          isActiveSession: false,
          hasPendingOfferTransfer: true,
          sessionHasPeerConnection: false,
          isInitiator: false,
          hasActiveTransferAdmission: false,
        ),
      );

      expect(
          disposition, WebRTCIncomingCandidateDisposition.bufferPendingOffer);
    });

    test('queues active-session candidates until the peer is ready', () {
      final disposition = WebRTCIncomingCandidateRouter.decide(
        const WebRTCIncomingCandidateState(
          transferId: 'transfer-a',
          isActiveSession: true,
          hasPendingOfferTransfer: false,
          sessionHasPeerConnection: false,
          isInitiator: false,
          hasActiveTransferAdmission: true,
        ),
      );

      expect(
          disposition, WebRTCIncomingCandidateDisposition.queueActiveSession);
    });

    test('queues pre-validation candidates before offer handling starts', () {
      final disposition = WebRTCIncomingCandidateRouter.decide(
        const WebRTCIncomingCandidateState(
          transferId: 'transfer-a',
          isActiveSession: false,
          hasPendingOfferTransfer: false,
          sessionHasPeerConnection: false,
          isInitiator: false,
          hasActiveTransferAdmission: true,
        ),
      );

      expect(
        disposition,
        WebRTCIncomingCandidateDisposition.queuePreValidation,
      );
    });

    test('applies candidates once the session has a peer connection', () {
      final disposition = WebRTCIncomingCandidateRouter.decide(
        const WebRTCIncomingCandidateState(
          transferId: 'transfer-a',
          isActiveSession: true,
          hasPendingOfferTransfer: false,
          sessionHasPeerConnection: true,
          isInitiator: false,
          hasActiveTransferAdmission: true,
        ),
      );

      expect(disposition, WebRTCIncomingCandidateDisposition.applyNow);
    });

    test('ignores unrelated candidates when no session state matches', () {
      final disposition = WebRTCIncomingCandidateRouter.decide(
        const WebRTCIncomingCandidateState(
          transferId: 'transfer-a',
          isActiveSession: false,
          hasPendingOfferTransfer: false,
          sessionHasPeerConnection: false,
          isInitiator: true,
          hasActiveTransferAdmission: false,
        ),
      );

      expect(disposition, WebRTCIncomingCandidateDisposition.ignoreMismatch);
    });
  });
}
