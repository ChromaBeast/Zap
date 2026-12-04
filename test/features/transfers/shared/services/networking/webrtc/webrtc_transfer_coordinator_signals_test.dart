import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_log_file_service.dart';
import 'package:zap/shared/state/zap.dart';
import '../../../../../../shared/get_storage_test_support.dart';

import 'webrtc_manager_test_fakes.dart';

/// Coverage for webrtc_transfer_coordinator.dart and the reachable halves of
/// webrtc_signaling_handler_candidates.dart, driven end-to-end through the
/// public init() -> WebRTCSignalingService.listen() wiring against a faked
/// FirebaseDatabase. Offers are validated against a missing RTDB node so the
/// handlers exit before any flutter_webrtc platform call.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeWebRTCAuthService authService;
  late FakeSignalFirebaseDatabase firebaseDatabase;
  late FakeTurnCredentialsService turnService;
  late FakeTransferLogFileService logFile;
  late WebRTCManager manager;
  final webrtcCalls = <String>[];

  setUp(() async {
    Zap.reset();
    Zap.testMode = true;
    await initTestStorage('webrtc_signals');
    const webrtcChannel = MethodChannel('FlutterWebRTC.Method');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(webrtcChannel, (call) async {
      webrtcCalls.add(call.method);
      switch (call.method) {
        case 'initialize':
          return null;
        case 'createPeerConnection':
          return <String, dynamic>{'peerConnectionId': 'test-pc'};
        case 'peerConnectionClose':
          return null;
        case 'createDataChannel':
          return <String, dynamic>{'dataChannelId': 'test-dc'};
        case 'setRemoteDescription':
        case 'peerConnectionSetRemoteDescription':
          return null;
        case 'createAnswer':
        case 'peerConnectionCreateAnswer':
          return <String, dynamic>{'type': 'answer', 'sdp': 'v=0 answer'};
        case 'setLocalDescription':
        case 'peerConnectionSetLocalDescription':
          return null;
        default:
          return null;
      }
    });
    authService = FakeWebRTCAuthService(uid: 'coord-uid');
    firebaseDatabase = FakeSignalFirebaseDatabase();
    turnService = FakeTurnCredentialsService();
    logFile = FakeTransferLogFileService();
    Zap.put<TransferLogFileService>(logFile);
    manager = WebRTCManager(
      auth: authService,
      db: firebaseDatabase,
      turnCredentialsService: turnService,
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('FlutterWebRTC.Method'), null);
    manager.dispose();
    firebaseDatabase.dispose();
    Zap.reset();
  });

  Map<String, Object?> signal(
    String type, {
    required String transferId,
    Map<String, Object?> extra = const {},
  }) {
    return {
      'type': type,
      'senderId': 'remote-sender',
      'senderDeviceId': 'remote-device',
      'transferId': transferId,
      'ts': DateTime.now().millisecondsSinceEpoch,
      ...extra,
    };
  }

  void push(Map<String, Object?> payload) {
    firebaseDatabase.signalingRef('coord-uid', 'device-1').emitChild(payload);
  }

  Iterable<String> loggedStages(String stage) => logFile.lines
      .where((line) => line.contains('stage: $stage'))
      .map((_) => stage);

  setUp(() async {
    await manager.init('device-1');
    expect(manager.isSignalingReadyForDevice('device-1'), isTrue);
  });

  test('init wires signaling listeners and logs readiness stages', () {
    final stages = logFile.lines.map((line) {
      final match = RegExp(r'stage: ([a-z_]+)').firstMatch(line);
      return match?.group(1);
    }).toSet();
    expect(
        stages, containsAll(<String>['signaling_init', 'signaling_listening']));
  });

  test('offer for unknown RTDB session retries validation then rejects',
      () async {
    push(signal('offer',
        transferId: 'offer-t1',
        extra: {'sdp': 'v=0 offer', 'sdpType': 'offer'}));

    // Two 300ms validation retries plus scheduling slack.
    await Future<void>.delayed(const Duration(milliseconds: 1200));

    expect(loggedStages('offer_received'), hasLength(1));
    expect(
        loggedStages('session_validation_failed_missing_session'), hasLength(3),
        reason: 'three attempts before giving up');
    expect(loggedStages('session_validation_retrying'), hasLength(2));
    final retries = logFile.lines
        .where((line) => line.contains('stage: session_validation_retrying'))
        .toList();
    expect(retries.first, contains('attempt: 1'));
    expect(retries.last, contains('attempt: 2'));

    final rejected = logFile.lines.lastWhere(
        (line) => line.contains('stage: offer_rejected_invalid_session'));
    expect(rejected, contains('transferId: offer-t1'));
    expect(loggedStages('session_validation_passed'), isEmpty,
        reason:
            'validation never succeeded, so no peer connection work starts');
  });

  test('an offer for an unverified session is never applied', () async {
    webrtcCalls.clear();
    push(signal('offer',
        transferId: 'offer-unverified',
        extra: {'sdp': 'v=0 offer', 'sdpType': 'offer'}));

    await Future<void>.delayed(const Duration(milliseconds: 1200));

    expect(loggedStages('offer_rejected_invalid_session'), hasLength(1));
    expect(
      webrtcCalls.where((method) => method.contains('RemoteDescription')),
      isEmpty,
      reason: 'the sender was never validated, so its SDP must not be used',
    );
  });

  test('answer for unknown session is ignored with mismatch metadata',
      () async {
    push(signal('answer',
        transferId: 'ghost-answer',
        extra: {'sdp': 'v=0 answer', 'sdpType': 'answer'}));
    await pumpEventQueue();

    expect(loggedStages('answer_mismatch'), hasLength(1));
    final line = logFile.lines
        .lastWhere((line) => line.contains('stage: answer_mismatch'));
    expect(line, contains('activeSessionId: null'));
    expect(loggedStages('answer_applied'), isEmpty);
  });

  test('candidate for unknown un-admitted transfer is treated as mismatch',
      () async {
    push(signal('candidate', transferId: 'ghost-candidate', extra: {
      'candidate':
          'candidate:842163049 1 udp 1677729535 192.168.1.50 54400 typ host',
      'sdpMid': '0',
      'sdpMLineIndex': 0,
    }));
    await pumpEventQueue();

    expect(loggedStages('candidate_mismatch'), hasLength(1));
    expect(loggedStages('candidate_received'), isEmpty);
  });

  test('active pc-less session queues candidates with parsed metadata',
      () async {
    manager.bindOutgoingTransferToSession(
      transferSessionId: 'live-1',
      transferId: 'file-live',
      fileName: 'live.txt',
      fileSize: 11,
    );

    push(signal('candidate', transferId: 'live-1', extra: {
      'candidate':
          'candidate:842163049 1 udp 1677729535 192.168.1.50 54400 typ host generation 0 ufrag ESz9 network-id 1',
      'sdpMid': '0',
      'sdpMLineIndex': 0,
    }));
    push(signal('candidate', transferId: 'live-1', extra: {
      'candidate':
          'candidate:3348238390 2 tcp 1518280447 34.72.123.45 9 typ host tcptype active',
      'sdpMid': '0',
      'sdpMLineIndex': 0,
    }));
    await pumpEventQueue();

    final received = logFile.lines
        .where((line) => line.contains('stage: candidate_received'))
        .toList();
    expect(received, hasLength(2));
    expect(received[0], contains('candidateType: host'));
    expect(received[0], contains('candidateProtocol: udp'));
    expect(received[0], contains('disposition: queueActiveSession'));

    final queued = logFile.lines
        .where((line) =>
            line.contains('stage: candidate_queued_no_peer_connection'))
        .toList();
    expect(queued, hasLength(2));
    expect(queued[0], contains('candidateAddress: 192.168.1.50'));
    expect(queued[0], contains('isPrivateCandidateAddress: true'));
    expect(queued[0], contains('queuedCount: 1'));
    expect(queued[1], contains('candidateProtocol: tcp'));
    expect(queued[1], contains('candidateAddress: 34.72.123.45'));
    expect(queued[1], contains('isPrivateCandidateAddress: false'));
    expect(queued[1], contains('queuedCount: 2'));
  });

  test('candidate queue enforces the 500-entry cap and drops overflow',
      () async {
    manager.bindOutgoingTransferToSession(
      transferSessionId: 'cap-1',
      transferId: 'file-cap',
      fileName: 'cap.txt',
      fileSize: 1,
    );

    final candidateJson =
        'candidate:1 1 udp 1677729535 10.0.0.9 40000 typ host';
    for (var i = 0; i < 501; i++) {
      push(signal('candidate',
          transferId: 'cap-1',
          extra: {'candidate': candidateJson, 'sdpMid': '0'}));
    }
    await pumpEventQueue();

    final queuedCount = logFile.lines
        .where((line) =>
            line.contains('stage: candidate_queued_no_peer_connection'))
        .length;
    expect(queuedCount, 500);

    final dropped = logFile.lines.lastWhere(
        (line) => line.contains('stage: candidate_queue_limit_exceeded'));
    expect(dropped, contains('queuedCount: 500'));
    expect(dropped, contains('maxQueuedCandidates: 500'));
    expect(dropped, contains('reason: peer_connection_null'));
    expect(dropped, contains('transferId: cap-1'));
  });

  test(
      'malformed signals are dropped by the signaling layer without reaching handlers',
      () async {
    final capture = ZapLogCapture()..install();
    try {
      // Offer missing its SDP field fails parsing inside the signal mapper.
      push(signal('offer', transferId: 'bad-offer'));
      // Candidate missing the raw candidate string fails the same way.
      push(signal('candidate', transferId: 'bad-candidate'));
      await pumpEventQueue();
      await Future<void>.delayed(const Duration(milliseconds: 30));
    } finally {
      capture.restore();
    }

    expect(loggedStages('offer_received'), isEmpty);
    expect(loggedStages('candidate_received'), isEmpty);
    expect(capture.matching('Error handling message'), hasLength(2));
  });
}
