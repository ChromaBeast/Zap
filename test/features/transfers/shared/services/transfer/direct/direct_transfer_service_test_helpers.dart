part of 'direct_transfer_service_test.dart';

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
    routeKind:
        sameLocalNetwork ? TransferRouteKind.lan : TransferRouteKind.remote,
    connectionSubtype: sameLocalNetwork
        ? TransferConnectionSubtype.webrtcDirect
        : TransferConnectionSubtype.webrtcRelay,
    fallbackUsed: false,
    fallbackChain: const <String>[],
    setupLatencyMs: 0,
  );
}

class _FakeUser extends Mock implements User {
  @override
  String get uid => 'user-2';
}

class _FakeAuthService extends AuthService {
  _FakeAuthService({User? user})
      : mockUser = user ?? _FakeUser(),
        super(
          auth: _MockFirebaseAuth(),
          firestore: _MockFirebaseFirestore(),
        );

  User? mockUser;

  @override
  User? get currentUser => mockUser;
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
  List<String?> networkHintHashes = <String?>[];

  @override
  Future<TransferSessionCreateResult> createSessionResult({
    required String recipientUid,
    required String recipientDeviceId,
    required String senderDeviceId,
    String? transferId,
    String? friendRequestId,
  }) async {
    createCalls += 1;
    final networkHintHash =
        networkHintHashes.isEmpty ? null : networkHintHashes.removeAt(0);
    return TransferSessionCreateResult(
      transferId: 'session-$createCalls',
      sessionRecord: TransferSessionRecord(
        recipientUid: recipientUid,
        recipientDeviceId: recipientDeviceId,
        senderDeviceId: senderDeviceId,
        createdAt: 1,
        expiresAt: 1,
        status: TransferProgressStatus.pending,
        networkHintHash: networkHintHash,
      ),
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

class _EventCall {
  final String name;
  final Map<String, dynamic>? data;

  const _EventCall(this.name, this.data);
}
