import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_admission.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_diagnostics_policy.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_log_file_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_telemetry_service.dart';
import 'package:zap/shared/state/zap.dart';

import 'webrtc_manager_test_fakes.dart';

/// Coverage for webrtc_transfer_logging.dart via its public triggers
/// (slot acquisition, closeTransferSession) and public reader
/// (buildDebugReport), with Zap.log captured through debugPrint and the
/// log-file/telemetry sinks replaced by recording fakes.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeWebRTCAuthService authService;
  late FakeSignalFirebaseDatabase firebaseDatabase;
  late FakeTurnCredentialsService turnService;
  late FakeTransferLogFileService logFile;
  late FakeTransferTelemetryService telemetry;
  late WebRTCManager manager;

  setUp(() {
    Zap.reset();
    Zap.testMode = true;
    authService = FakeWebRTCAuthService(uid: 'logging-uid');
    firebaseDatabase = FakeSignalFirebaseDatabase();
    turnService = FakeTurnCredentialsService();
    logFile = FakeTransferLogFileService();
    telemetry = FakeTransferTelemetryService();
    Zap.put<TransferLogFileService>(logFile);
    Zap.put<TransferTelemetryService>(telemetry);
    manager = WebRTCManager(
      auth: authService,
      db: firebaseDatabase,
      turnCredentialsService: turnService,
    );
  });

  tearDown(() {
    manager.dispose();
    firebaseDatabase.dispose();
    Zap.reset();
  });

  test('each stage emits one TransferState line to debugPrint and the file sink',
      () {
    final capture = ZapLogCapture()..install();
    try {
      manager.tryAcquireTransferSlot('ctx-log-1');

      expect(logFile.lines, hasLength(1));
      final line = logFile.lines.single;
      expect(line, startsWith('TransferState: {'));
      expect(line, contains('stage: transfer_admission_acquired'));
      expect(line, contains('context: ctx-log-1'));

      // Zap.log prefixes its output; the file sink receives the bare line.
      expect(capture.matching('TransferState:'), isNotEmpty);
      expect(capture.matching('transfer_admission_acquired'), hasLength(1));
    } finally {
      capture.restore();
    }
  });

  test('telemetry sink receives raw id plus allowlist-sanitized payload', () async {
    // keepWarm is the close path that logs WITH a transferId; the
    // missing-session reset branch logs without one and skips telemetry.
    await manager.closeTransferSession(
      transferSessionId: 'tid-sanitize',
      reason: 'closed-x',
      keepWarm: true,
    );

    final events = telemetry.recorded
        .where((event) => event.transferId == 'tid-sanitize')
        .toList();
    expect(events, hasLength(1));
    expect(events.single.step, 'webrtc_connection_kept_warm');

    final sanitized = events.single.data!;
    expect(sanitized['transferHash'], TransferDiagnosticsPolicy.publicId('tid-sanitize'));
    expect(sanitized['reason'], 'closed-x');
    expect(sanitized['initiator'], isFalse);
    expect(sanitized.keys, isNot(contains('targetTransferSessionId')),
        reason: 'only allowlisted keys survive sanitization');
  });

  test('debug ring stores raw transfer ids and caps at 250 evicting oldest',
      () async {
    // keepWarm closes carry the raw transferId into the event, making the
    // eviction order observable.
    for (var i = 0; i < 260; i++) {
      await manager.closeTransferSession(
        transferSessionId: 'ring-$i',
        reason: 'cap-drive',
        keepWarm: true,
      );
    }

    // One event per iteration -> 260 recorded, ring keeps the newest 250.
    expect(manager.debugEvents.length, 250);
    final first = manager.debugEvents.first;
    expect(first.transferId, 'ring-10');
    expect(first.stage, 'connection_kept_warm');
    expect(manager.debugEvents.last.transferId, 'ring-259');
    expect(
      manager.debugEvents.map((event) => event.transferId),
      isNot(contains('ring-0')),
    );
  });

  test('buildDebugReport formats header, summaries and event lines', () async {
    await manager.closeTransferSession(
      transferSessionId: 'report-t1',
      reason: 'r1',
    );

    final report = manager.buildDebugReport();

    expect(report, startsWith('Zap WebRTC Debug Report'));
    expect(report, contains('generatedAt='));
    expect(report, contains('candidateSummary='
        'localRelayCandidate=no | remoteRelayCandidate=no | '
        'remoteRelayAdded=no | selectedRelayPair=no | dataChannelOpened=no'));
    expect(report, contains('selectedPair=none'));
    expect(report, contains('connectionState='));
    expect(report, contains('iceConnectionState='));
    expect(report, contains('iceGatheringState='));
    expect(report, contains('dataChannelState='));
    expect(report, contains('events=1'));
    expect(report, contains('---'));
    expect(report, matches(RegExp(r'\[\d{4}-\d{2}-\d{2}T[^\]]+\] '
        r'connection_artifacts_reset_missing_session \{')));
  });

  test('buildDebugReport falls back to recent events when the public-id filter misses',
      () async {
    await manager.closeTransferSession(
      transferSessionId: 'report-a',
      reason: 'ra',
    );
    await manager.closeTransferSession(
      transferSessionId: 'report-b',
      reason: 'rb',
    );

    // In debug builds events keep RAW ids while the filter compares against
    // the hashed public id, so filtering by a raw id finds nothing and the
    // report falls back to the recent-events slice.
    final report = manager.buildDebugReport(transferId: 'report-a');
    final publicA = TransferDiagnosticsPolicy.publicId('report-a');
    expect(report, contains('transferId=$publicA'));
    expect(report, contains('events=2'), reason: 'fallback keeps all events');
    expect(report, contains('reason: ra'));
    expect(report, contains('reason: rb'));
  });
}
