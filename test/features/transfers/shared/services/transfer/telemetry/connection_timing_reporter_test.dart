import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/connection_timing_report.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/connection_timing_reporter.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_performance_reporting_service.dart';

import '../../../../../../shared/get_storage_test_support.dart';

WebRTCDebugEvent _event(
  String stage,
  DateTime at, [
  Map<String, dynamic> data = const {},
]) =>
    WebRTCDebugEvent(stage: stage, timestamp: at, data: data);

void main() {
  final t0 = DateTime(2026, 1, 1, 12);
  DateTime at(int ms) => t0.add(Duration(milliseconds: ms));

  group('ConnectionTimingReport', () {
    test('derives phase timings, restarts and relay flags', () {
      final report = ConnectionTimingReport.build(
        events: [
          _event('connect_turn_refresh_started', at(0)),
          _event('connect_turn_refresh_completed', at(900), {'elapsedMs': 900}),
          _event('turn_deadline_missed', at(750)),
          _event('connect_configuration_built', at(910),
              {'connectionProfile': 'balanced'}),
          _event('offer_sent', at(1000)),
          _event('answer_applied', at(1400)),
          _event('ice_stalled_watchdog_triggered', at(3500)),
          _event('ice_restart_offer_created', at(3600)),
          _event('ice_connection_state_changed', at(5000),
              {'iceConnectionState': 'RTCIceConnectionStateConnected'}),
          _event('wait_open_completed', at(5200)),
        ],
        outcome: ConnectionTimingOutcome.success,
        endedAt: at(5200),
        relayed: false,
        platform: 'windows',
        appVersion: '1.0.70',
        network: 'cellular',
      );

      expect(report, {
        'outcome': 'success',
        'route': 'relay',
        'platform': 'windows',
        'network': 'cellular',
        'app_version': '1.0.70',
        'profile': 'balanced',
        'total_ms': 5200,
        'turn_fetch_ms': 900,
        'signaling_ms': 400,
        'ice_ms': 4000,
        'dc_open_ms': 5200,
        'turn_deadline_missed': true,
        'watchdog_fired': true,
        'ice_restarts': 1,
      });
    });

    test('marks a failed attempt without relay evidence as unknown route', () {
      final report = ConnectionTimingReport.build(
        events: [_event('connect_turn_refresh_started', at(0))],
        outcome: ConnectionTimingOutcome.timeout,
        endedAt: at(30000),
        relayed: false,
        platform: 'android',
      );

      expect(report['outcome'], 'timeout');
      expect(report['route'], 'unknown');
      expect(report['network'], 'unknown');
      expect(report['total_ms'], 30000);
      expect(report.containsKey('ice_ms'), isFalse);
      expect(report.containsKey('app_version'), isFalse);
    });
  });

  group('network label', () {
    test('prefers cellular, then wifi, then ethernet', () {
      expect(
        ConnectionTimingReporter.networkLabelFor(
            [ConnectivityResult.wifi, ConnectivityResult.mobile]),
        'cellular',
      );
      expect(
        ConnectionTimingReporter.networkLabelFor([ConnectivityResult.wifi]),
        'wifi',
      );
      expect(
        ConnectionTimingReporter.networkLabelFor([ConnectivityResult.ethernet]),
        'ethernet',
      );
      expect(
        ConnectionTimingReporter.networkLabelFor([ConnectivityResult.none]),
        'unknown',
      );
    });
  });

  group('ConnectionTimingReporter', () {
    late GetStorage storage;

    setUp(() async {
      storage = await initTestStorage('connection_timing_reporter');
      await storage.erase();
      await TransferPerformanceReportingService.setEnabled(true);
      ConnectionTimingReporter.resetForTest();
      ConnectionTimingReporter.reportInDebug = true;
      ConnectionTimingReporter.networkProbeOverride = () async => 'wifi';
    });

    tearDown(ConnectionTimingReporter.resetForTest);

    // The reporter does async work (network probe, storage reads) before it
    // calls the invoker; a zero-length delay is too short on a loaded CI box.
    Future<void> flush() =>
        Future<void>.delayed(const Duration(milliseconds: 50));

    test('sends one report per session and dedupes repeats', () async {
      final sent = <Map<String, Object>>[];
      ConnectionTimingReporter.invokerOverride = (r) async => sent.add(r);

      for (var i = 0; i < 2; i++) {
        ConnectionTimingReporter.report(
          sessionKey: 'session-1',
          events: [_event('connect_turn_refresh_started', at(0))],
          outcome: ConnectionTimingOutcome.failed,
          relayed: false,
          endedAt: at(1000),
        );
      }
      await flush();
      await flush();

      expect(sent, hasLength(1));
      expect(sent.single['outcome'], 'failed');
      expect(sent.single['network'], 'wifi');
    });

    test('sends nothing when the user opted out', () async {
      await TransferPerformanceReportingService.setEnabled(false);
      final sent = <Map<String, Object>>[];
      ConnectionTimingReporter.invokerOverride = (r) async => sent.add(r);

      ConnectionTimingReporter.report(
        sessionKey: 'session-2',
        events: const [],
        outcome: ConnectionTimingOutcome.success,
        relayed: false,
      );
      await flush();

      expect(sent, isEmpty);
    });

    test('swallows sink errors', () async {
      ConnectionTimingReporter.invokerOverride =
          (_) async => throw StateError('offline');

      ConnectionTimingReporter.report(
        sessionKey: 'session-3',
        events: const [],
        outcome: ConnectionTimingOutcome.success,
        relayed: false,
      );
      await flush();
      await flush();
    });
  });
}
