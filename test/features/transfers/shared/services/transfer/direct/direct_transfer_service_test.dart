import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_async/fake_async.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/direct/direct_transfer_models.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/direct/direct_transfer_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/direct/transfer_transport_override_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/session/transfer_session_service.dart';
import 'package:unishare_app/shared/services/device/device_service.dart';

void main() {
  group('DirectTransferService', () {
    late _FakeAuthService authService;
    late _FakeDeviceService deviceService;
    late _FakeTransferSessionService sessionService;
    late _FakeTransferTransportOverrideService overrideService;
    late _FakeDirectTransferWebRTCClient webRTCClient;
    late DirectTransferService service;

    setUp(() {
      authService = _FakeAuthService();
      deviceService = _FakeDeviceService();
      sessionService = _FakeTransferSessionService();
      overrideService = _FakeTransferTransportOverrideService();
      webRTCClient = _FakeDirectTransferWebRTCClient();

      service = DirectTransferService(
        authService: authService,
        deviceService: deviceService,
        sessionService: sessionService,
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
  });
}

DirectTransferTarget _target() {
  return const DirectTransferTarget(
    recipientUid: 'user-2',
    recipientDeviceId: 'device-2',
    displayName: 'Target Device',
    sameLocalNetworkHint: false,
  );
}

DirectTransferConnection _connection({
  required String sessionId,
  required bool sameLocalNetwork,
  required bool allowPrivateHostCandidates,
  required WebRTCTransportPreference effectivePreference,
  required WebRTCConnectionProfile connectionProfile,
}) {
  return DirectTransferConnection(
    sessionId: sessionId,
    sameLocalNetwork: sameLocalNetwork,
    allowPrivateHostCandidates: allowPrivateHostCandidates,
    effectivePreference: effectivePreference,
    connectionProfile: connectionProfile,
    sessionResult: TransferSessionCreateResult(transferId: sessionId),
  );
}

class _FakeAuthService extends AuthService {
  _FakeAuthService()
      : super(
          auth: _MockFirebaseAuth(),
          firestore: _MockFirebaseFirestore(),
        );

  @override
  User? get currentUser => null;
}

class _FakeDeviceService extends DeviceService {
  _FakeDeviceService()
      : super(
          db: _MockFirebaseDatabase(),
          auth: _MockFirebaseAuth(),
        );

  int refreshCalls = 0;

  @override
  String? get currentDeviceId => 'device-1';

  @override
  Future<void> refreshNetworkContext({bool syncToDatabase = true}) async {
    refreshCalls += 1;
  }
}

class _FakeTransferSessionService extends TransferSessionService {
  _FakeTransferSessionService()
      : super(
          authService: _FakeAuthService(),
          functions: _MockFirebaseFunctions(),
        );

  int createCalls = 0;

  @override
  Future<TransferSessionCreateResult> createSessionResult({
    required String recipientUid,
    required String recipientDeviceId,
    required String senderDeviceId,
    String? transferId,
  }) async {
    createCalls += 1;
    return TransferSessionCreateResult(
      transferId: 'session-$createCalls',
    );
  }
}

class _FakeTransferTransportOverrideService
    extends TransferTransportOverrideService {
  _FakeTransferTransportOverrideService() : super(storage: _MockGetStorage());

  @override
  TransferTransportOverride get overrideMode => TransferTransportOverride.auto;
}

class _MockFirebaseFunctions extends Mock implements FirebaseFunctions {}

class _MockFirebaseAuth extends Mock implements FirebaseAuth {}

class _MockFirebaseFirestore extends Mock implements FirebaseFirestore {}

class _MockFirebaseDatabase extends Mock implements FirebaseDatabase {}

class _MockGetStorage extends Mock implements GetStorage {}

class _FakeDirectTransferWebRTCClient implements DirectTransferWebRTCClient {
  final closeCalls = <_CloseCall>[];
  final waitForConnectionSlotCalls = <_SlotCall>[];
  final startConnectionCalls = <_StartCall>[];
  final waitUntilConnectedCalls = <_WaitCall>[];
  List<Object?> waitUntilConnectedErrors = <Object?>[];
  bool canReuseResult = true;

  @override
  bool canReuseTransferSession({
    required String transferSessionId,
    required String targetDeviceId,
    String? targetUserId,
  }) {
    return canReuseResult;
  }

  @override
  Future<void> closeTransferSession({
    required String transferSessionId,
    required String reason,
    bool keepWarm = false,
    bool preserveTransferSlot = false,
  }) async {
    closeCalls.add(
      _CloseCall(
        transferSessionId: transferSessionId,
        reason: reason,
        keepWarm: keepWarm,
        preserveTransferSlot: preserveTransferSlot,
      ),
    );
  }

  @override
  Future<void> startConnection(
    String targetDeviceId, {
    String? targetUserId,
    String? displayName,
    String? transferSessionId,
    bool forceRelay = false,
    bool allowPrivateHostCandidates = true,
    WebRTCConnectionProfile connectionProfile =
        WebRTCConnectionProfile.balanced,
  }) async {
    startConnectionCalls.add(
      _StartCall(
        targetDeviceId: targetDeviceId,
        targetUserId: targetUserId,
        displayName: displayName,
        transferSessionId: transferSessionId,
        forceRelay: forceRelay,
        allowPrivateHostCandidates: allowPrivateHostCandidates,
        connectionProfile: connectionProfile,
      ),
    );
  }

  @override
  Future<void> waitForConnectionSlot({
    required String transferSessionId,
    int timeoutSeconds = 90,
  }) async {
    waitForConnectionSlotCalls.add(
      _SlotCall(
        transferSessionId: transferSessionId,
        timeoutSeconds: timeoutSeconds,
      ),
    );
  }

  @override
  Future<void> waitUntilConnected({
    int timeoutSeconds = 30,
    String? transferSessionId,
  }) async {
    waitUntilConnectedCalls.add(
      _WaitCall(
        transferSessionId: transferSessionId,
        timeoutSeconds: timeoutSeconds,
      ),
    );
    if (waitUntilConnectedErrors.isNotEmpty) {
      final error = waitUntilConnectedErrors.removeAt(0);
      if (error != null) {
        throw error;
      }
    }
  }
}

class _CloseCall {
  final String transferSessionId;
  final String reason;
  final bool keepWarm;
  final bool preserveTransferSlot;

  const _CloseCall({
    required this.transferSessionId,
    required this.reason,
    required this.keepWarm,
    required this.preserveTransferSlot,
  });
}

class _SlotCall {
  final String transferSessionId;
  final int timeoutSeconds;

  const _SlotCall({
    required this.transferSessionId,
    required this.timeoutSeconds,
  });
}

class _StartCall {
  final String targetDeviceId;
  final String? targetUserId;
  final String? displayName;
  final String? transferSessionId;
  final bool forceRelay;
  final bool allowPrivateHostCandidates;
  final WebRTCConnectionProfile connectionProfile;

  const _StartCall({
    required this.targetDeviceId,
    required this.targetUserId,
    required this.displayName,
    required this.transferSessionId,
    required this.forceRelay,
    required this.allowPrivateHostCandidates,
    required this.connectionProfile,
  });
}

class _WaitCall {
  final String? transferSessionId;
  final int timeoutSeconds;

  const _WaitCall({
    required this.transferSessionId,
    required this.timeoutSeconds,
  });
}
