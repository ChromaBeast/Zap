import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_performance_reporting_service.dart';

import '../../../../../../shared/get_storage_test_support.dart';

class _FakeWebRTCManager extends Fake implements WebRTCManager {
  _FakeWebRTCManager({
    this.debugEvents = const [],
    this.currentConnectionRoute = WebRTCConnectionRoute.directInternet,
  });

  @override
  final List<WebRTCDebugEvent> debugEvents;

  @override
  final WebRTCConnectionRoute currentConnectionRoute;
}

void main() {
  group('TransferPerformanceReportingService', () {
    late GetStorage storage;

    setUp(() async {
      storage = await initTestStorage('perf_reporting');
      await storage.erase();
    });

    test('isEnabled defaults to false when unset (opt-in)', () {
      expect(TransferPerformanceReportingService.isEnabled(), isFalse);
    });

    test('setEnabled changes isEnabled state', () async {
      await TransferPerformanceReportingService.setEnabled(false);
      expect(TransferPerformanceReportingService.isEnabled(), isFalse);

      await TransferPerformanceReportingService.setEnabled(true);
      expect(TransferPerformanceReportingService.isEnabled(), isTrue);
    });

    test('reportTransfer does not throw when disabled', () async {
      await TransferPerformanceReportingService.setEnabled(false);
      final manager = _FakeWebRTCManager();

      await expectLater(
        TransferPerformanceReportingService.reportTransfer(
          transferId: 't-disabled',
          manager: manager,
        ),
        completes,
      );
    });

    test('reportTransfer parses sender events and executes safely', () async {
      await TransferPerformanceReportingService.setEnabled(true);
      final t0 = DateTime(2026, 1, 1, 12, 0, 0);
      final events = <WebRTCDebugEvent>[
        WebRTCDebugEvent(stage: 'connect_requested', timestamp: t0),
        WebRTCDebugEvent(
          stage: 'offer_sent',
          timestamp: t0.add(const Duration(milliseconds: 50)),
        ),
        WebRTCDebugEvent(
          stage: 'answer_applied',
          timestamp: t0.add(const Duration(milliseconds: 250)),
        ),
        WebRTCDebugEvent(
          stage: 'ice_connection_state_changed',
          timestamp: t0.add(const Duration(milliseconds: 400)),
          data: {
            'iceConnectionState':
                'RTCIceConnectionState.RTCIceConnectionStateConnected'
          },
        ),
        WebRTCDebugEvent(
          stage: 'wait_open_completed',
          timestamp: t0.add(const Duration(milliseconds: 450)),
        ),
        WebRTCDebugEvent(
          stage: 'data_channel_message_text',
          timestamp: t0.add(const Duration(milliseconds: 460)),
          data: {'messageType': 'crypto_init'},
        ),
        WebRTCDebugEvent(
          stage: 'data_channel_message_text',
          timestamp: t0.add(const Duration(milliseconds: 490)),
          data: {'messageType': 'crypto_ready'},
        ),
        WebRTCDebugEvent(
          stage: 'send_first_binary_chunk',
          timestamp: t0.add(const Duration(milliseconds: 520)),
        ),
      ];

      final manager = _FakeWebRTCManager(
        debugEvents: events,
        currentConnectionRoute: WebRTCConnectionRoute.directInternet,
      );

      await expectLater(
        TransferPerformanceReportingService.reportTransfer(
          transferId: 't-sender-direct',
          manager: manager,
          fileSizeBytes: 1048576,
          durationMs: 800,
          isSender: true,
        ),
        completes,
      );
    });

    test('reportTransfer detects relay route and receiver events safely',
        () async {
      await TransferPerformanceReportingService.setEnabled(true);
      final t0 = DateTime(2026, 1, 1, 12, 0, 0);
      final events = <WebRTCDebugEvent>[
        WebRTCDebugEvent(stage: 'offer_handling_started', timestamp: t0),
        WebRTCDebugEvent(
          stage: 'relay_configuration_applied',
          timestamp: t0.add(const Duration(milliseconds: 100)),
        ),
        WebRTCDebugEvent(
          stage: 'answer_sent',
          timestamp: t0.add(const Duration(milliseconds: 200)),
        ),
        WebRTCDebugEvent(
          stage: 'data_channel_first_binary_chunk',
          timestamp: t0.add(const Duration(milliseconds: 600)),
        ),
      ];

      final manager = _FakeWebRTCManager(
        debugEvents: events,
        currentConnectionRoute: WebRTCConnectionRoute.relayed,
      );

      await expectLater(
        TransferPerformanceReportingService.reportTransfer(
          transferId: 't-receiver-relay',
          manager: manager,
          fileSizeBytes: 524288,
          durationMs: 1200,
          isSender: false,
        ),
        completes,
      );
    });

    test(
        'reportLanTransfer and reportNearbyTransfer execute safely when enabled',
        () async {
      await TransferPerformanceReportingService.setEnabled(true);

      await expectLater(
        TransferPerformanceReportingService.reportLanTransfer(
          transferId: 'lan-1',
          fileSizeBytes: 2048000,
          durationMs: 500,
          isSender: true,
          isSuccess: true,
        ),
        completes,
      );

      await expectLater(
        TransferPerformanceReportingService.reportNearbyTransfer(
          transferId: 'nearby-1',
          fileSizeBytes: 1024000,
          durationMs: 400,
          isSender: false,
          isSuccess: true,
        ),
        completes,
      );
    });

    test('reportLanTransfer and reportNearbyTransfer do nothing when disabled',
        () async {
      await TransferPerformanceReportingService.setEnabled(false);

      await expectLater(
        TransferPerformanceReportingService.reportLanTransfer(
          transferId: 'lan-disabled',
          fileSizeBytes: 2048000,
          durationMs: 500,
          isSender: true,
        ),
        completes,
      );

      await expectLater(
        TransferPerformanceReportingService.reportNearbyTransfer(
          transferId: 'nearby-disabled',
          fileSizeBytes: 1024000,
          durationMs: 400,
          isSender: false,
        ),
        completes,
      );
    });
  });
}
