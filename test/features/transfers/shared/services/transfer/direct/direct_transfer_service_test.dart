import 'dart:async';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_async/fake_async.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/transfer_transport_override_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_reservation_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
part 'direct_transfer_service_test_helpers.dart';
void main() {
  group('DirectTransferService', () {
    late _FakeAuthService authService;
    late _FakeDeviceService deviceService;
    late _FakeTransferSessionService sessionService;
    late TransferSessionReservationService reservationService;
    late _FakeTransferTransportOverrideService overrideService;
    late _FakeDirectTransferWebRTCClient webRTCClient;
    late DirectTransferService service;
    setUp(() {
      authService = _FakeAuthService();
      deviceService = _FakeDeviceService();
      sessionService = _FakeTransferSessionService();
      reservationService = TransferSessionReservationService(
        sessionService: sessionService,
      );
      overrideService = _FakeTransferTransportOverrideService();
      webRTCClient = _FakeDirectTransferWebRTCClient();
      service = DirectTransferService(
        authService: authService,
        deviceService: deviceService,
        sessionService: sessionService,
        sessionReservationService: reservationService,
        webRTCClient: webRTCClient,
        transportOverrideService: overrideService,
      );
    });
    test('reuses a retained warm connection when the client allows it',
        () async {
      final target = _target();
      final warmConnection = _connection(
        sessionId: 'warm-session',
        sameLocalNetwork: true,
        allowPrivateHostCandidates: true,
        effectivePreference: WebRTCTransportPreference.preferDirect,
        connectionProfile: WebRTCConnectionProfile.lanOptimized,
      );
      await service.retainConnection(
        target: target,
        connection: warmConnection,
      );
      final connection = await service.connectToTarget(
        target: target,
        onStatus: (_, {detail}) {},
      );
      expect(identical(connection, warmConnection), isTrue);
      expect(sessionService.createCalls, 0);
      expect(deviceService.refreshCalls, 0);
      expect(webRTCClient.waitForConnectionSlotCalls, isEmpty);
      expect(webRTCClient.startConnectionCalls, isEmpty);
      expect(webRTCClient.waitUntilConnectedCalls, isEmpty);
      expect(webRTCClient.closeCalls.single.keepWarm, isTrue);
      expect(webRTCClient.closeCalls.single.reason, 'keep_warm');
      await service.closeConnection(
        connection: warmConnection,
        reason: 'test_cleanup',
      );
    });
    test('falls back to the direct attempt after a relay attempt times out',
        () async {
      final target = _target();
      webRTCClient.waitUntilConnectedErrors = [
        TimeoutException('relay attempt timed out'),
      ];
      final statuses = <String>[];
      final connection = await service.connectToTarget(
        target: target,
        onStatus: (status, {detail}) => statuses.add(status),
      );
      expect(statuses, [
        'Connecting (relay)...',
        'Connecting...',
      ]);
      expect(webRTCClient.waitForConnectionSlotCalls, hasLength(2));
      expect(webRTCClient.startConnectionCalls, hasLength(2));
      expect(webRTCClient.startConnectionCalls.first.forceRelay, isTrue);
      expect(webRTCClient.startConnectionCalls.last.forceRelay, isFalse);
      expect(webRTCClient.waitUntilConnectedCalls, hasLength(2));
      expect(webRTCClient.closeCalls, hasLength(1));
      expect(webRTCClient.closeCalls.single.reason, 'attempt_failed');
      expect(webRTCClient.closeCalls.single.preserveTransferSlot, isTrue);
      expect(connection.connectionProfile, WebRTCConnectionProfile.balanced);
    });
    test(
        'reuses the winning route/profile on the next connection to the same target',
        () async {
      final target = _target();
      webRTCClient.waitUntilConnectedErrors = [
        TimeoutException('relay attempt timed out'),
      ];
      final events = <_EventCall>[];
      final firstConnection = await service.connectToTarget(
        target: target,
        onStatus: (_, {detail}) {},
        onEvent: (event, {data}) => events.add(_EventCall(event, data)),
      );
      expect(
          firstConnection.connectionProfile, WebRTCConnectionProfile.balanced);
      expect(events.map((event) => event.name), contains('route_cache_miss'));
      expect(events.map((event) => event.name), contains('route_cache_stored'));
      expect(
        events.any((event) => event.name == 'route_cache_hit'),
        isFalse,
      );
      expect(deviceService.refreshCalls, 1);
      final firstStartCount = webRTCClient.startConnectionCalls.length;
      final firstSlotCount = webRTCClient.waitForConnectionSlotCalls.length;
      webRTCClient.waitUntilConnectedErrors = [];
      events.clear();
      final secondConnection = await service.connectToTarget(
        target: target,
        onStatus: (_, {detail}) {},
        onEvent: (event, {data}) => events.add(_EventCall(event, data)),
      );
      expect(
          secondConnection.connectionProfile, WebRTCConnectionProfile.balanced);
      expect(webRTCClient.startConnectionCalls.length, firstStartCount + 1);
      expect(webRTCClient.startConnectionCalls.last.forceRelay, isFalse);
      expect(
        webRTCClient.startConnectionCalls.last.connectionProfile,
        WebRTCConnectionProfile.balanced,
      );
      expect(
          webRTCClient.waitForConnectionSlotCalls.length, firstSlotCount + 1);
      expect(deviceService.refreshCalls, 1);
      expect(events.map((event) => event.name), contains('route_cache_hit'));
      expect(
        events.any((event) => event.name == 'route_plan_resolved'),
        isFalse,
      );
    });
    test('does not reuse cached route decisions across different networks',
        () async {
      final target = _target();
      sessionService.networkHintHashes = ['network-a', 'network-b'];
      webRTCClient.waitUntilConnectedErrors = [
        TimeoutException('relay attempt timed out'),
      ];
      final firstEvents = <_EventCall>[];
      await service.connectToTarget(
        target: target,
        onStatus: (_, {detail}) {},
        onEvent: (event, {data}) => firstEvents.add(_EventCall(event, data)),
      );
      expect(
          firstEvents.map((event) => event.name), contains('route_cache_miss'));
      expect(firstEvents.map((event) => event.name),
          contains('route_cache_stored'));
      expect(
        firstEvents.where((event) => event.name == 'route_cache_hit'),
        isEmpty,
      );
      webRTCClient.waitUntilConnectedErrors = [];
      final secondEvents = <_EventCall>[];
      await service.connectToTarget(
        target: target,
        onStatus: (_, {detail}) {},
        onEvent: (event, {data}) => secondEvents.add(_EventCall(event, data)),
      );
      expect(secondEvents.map((event) => event.name),
          contains('route_cache_miss'));
      expect(
        secondEvents.where((event) => event.name == 'route_cache_hit'),
        isEmpty,
      );
      expect(
        secondEvents.map((event) => event.name),
        contains('route_plan_resolved'),
      );
      expect(deviceService.refreshCalls, 2);
    });
    test('propagates the last timeout when every attempt fails', () async {
      final target = _target();
      webRTCClient.waitUntilConnectedErrors = [
        TimeoutException('relay attempt timed out'),
        TimeoutException('direct attempt timed out'),
      ];
      await expectLater(
        service.connectToTarget(
          target: target,
          onStatus: (_, {detail}) {},
        ),
        throwsA(isA<TimeoutException>()),
      );
      expect(webRTCClient.waitForConnectionSlotCalls, hasLength(2));
      expect(webRTCClient.startConnectionCalls, hasLength(2));
      expect(webRTCClient.closeCalls, hasLength(2));
      expect(webRTCClient.closeCalls.map((call) => call.reason), [
        'attempt_failed',
        'attempt_failed',
      ]);
      expect(
        webRTCClient.closeCalls.every((call) => call.preserveTransferSlot),
        isTrue,
      );
    });
    test('expires retained warm connections after the idle window', () {
      fakeAsync((async) {
        final target = _target();
        final connection = _connection(
          sessionId: 'warm-session',
          sameLocalNetwork: true,
          allowPrivateHostCandidates: true,
          effectivePreference: WebRTCTransportPreference.preferDirect,
          connectionProfile: WebRTCConnectionProfile.lanOptimized,
        );
        service.retainConnection(
          target: target,
          connection: connection,
          idleWindow: const Duration(seconds: 5),
        );
        expect(webRTCClient.closeCalls, hasLength(1));
        expect(webRTCClient.closeCalls.single.keepWarm, isTrue);
        async.elapse(const Duration(seconds: 5));
        expect(webRTCClient.closeCalls, hasLength(2));
        expect(webRTCClient.closeCalls.last.reason, 'warm_session_expired');
        expect(webRTCClient.closeCalls.last.keepWarm, isFalse);
      });
    });
    test(
        'retains the default warm connection window longer than the old cutoff',
        () {
      fakeAsync((async) {
        final target = _target();
        final connection = _connection(
          sessionId: 'warm-session',
          sameLocalNetwork: true,
          allowPrivateHostCandidates: true,
          effectivePreference: WebRTCTransportPreference.preferDirect,
          connectionProfile: WebRTCConnectionProfile.lanOptimized,
        );
        service.retainConnection(
          target: target,
          connection: connection,
        );
        expect(webRTCClient.closeCalls, hasLength(1));
        expect(webRTCClient.closeCalls.single.keepWarm, isTrue);
        async.elapse(const Duration(seconds: 16));
        expect(webRTCClient.closeCalls, hasLength(1));
        async.elapse(const Duration(seconds: 44));
        expect(webRTCClient.closeCalls, hasLength(2));
        expect(webRTCClient.closeCalls.last.reason, 'warm_session_expired');
        expect(webRTCClient.closeCalls.last.keepWarm, isFalse);
      });
    });
  });
}
