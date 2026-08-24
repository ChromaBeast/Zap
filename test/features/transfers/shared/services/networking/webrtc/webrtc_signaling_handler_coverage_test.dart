@Skip(
    'webrtc_signaling_handler.dart and webrtc_signaling_handler_candidates.dart '
    'are parts of webrtc_manager.dart whose members are all library-private '
    '(_isValidRemoteSessionDescription, _handleOffer, _handleAnswer, '
    '_enqueueCandidate, _handleRemoteCandidate, _flushCandidateQueue). They are '
    'unreachable from direct tests without lib/ changes. Three seams block '
    'coverage:\n'
    '(1) VISIBILITY: every member is library-private; tests can only reach them '
    'indirectly (see webrtc_transfer_coordinator_signals_test.dart, which drives '
    'candidate routing/parsing through public init()+signaling wiring).\n'
    '(2) PEER CONNECTION FACTORY: _handleOffer/_handleAnswer call the global '
    'createPeerConnection() from flutter_webrtc, which hits platform channels. '
    'Seam needed: an injectable factory on WebRTCManager (e.g. a '
    '`Future<RTCPeerConnection> Function(Map<Object?, Object?>)` field set in '
    'the constructor next to signaling/db) so tests can return a fake '
    'RTCPeerConnection (RTCPeerConnection is an abstract class and already '
    'fakeable; only the global function lookup cannot be intercepted).\n'
    '(3) SESSION ARTIFACT ATTACHMENT: _handleRemoteCandidate/_flushCandidateQueue '
    'success paths need session.peerConnection/dataChannel populated; there is '
    'no public API to attach fakes to a stored session. Seam needed: expose the '
    'session store or add a @visibleForTesting session accessor on '
    'WebRTCManager.\n'
    'The branches left uncovered by the indirect signal-driven tests are: SDP '
    'validation rejection, offer/answer apply + answer dedup, stale-peer aborts, '
    'answer sending, private-host candidate drop (allowPrivateHostCandidates is '
    'never false via public API), addCandidate success/failure, queue flushing, '
    'and the duplicate-offer branch (requires validation success, which reaches '
    'seam 2 first).')
library;

import 'package:flutter_test/flutter_test.dart';

void main() {
  // Kept so the skip reason above stays visible in CI output until the
  // signaling handlers get a public seam.
  test('WebRTC signaling handler coverage is intentionally indirect', () {
    expect(WebRTCSignalingHandlerCoverage.docReason, isNotEmpty);
  });
}

/// Placeholder documenting the blocked coverage; see the library-level skip.
class WebRTCSignalingHandlerCoverage {
  static const docReason =
      'Library-private part-file members; need injectable peer connection '
      'factory plus a session-artifact attachment seam.';
}
