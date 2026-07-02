part of 'smart_transfer_route_planner_test.dart';

class _FakeAuthService extends Fake implements AuthService {
  _FakeAuthService({required String uid}) : _currentUser = _FakeUser(uid);

  final User _currentUser;

  @override
  User? get currentUser => _currentUser;

  @override
  String? get currentUserId => _currentUser.uid;
}

class _FakeDeviceService extends Fake implements DeviceService {
  bool sameLocalNetwork = false;

  @override
  bool isLikelySameLocalNetwork(DeviceModel? device) => sameLocalNetwork;
}

class _FakeLocalNearbyService extends Fake implements LocalNearbyService {
  int devicePeerLookups = 0;
  int userPeerLookups = 0;
  LocalNearbyPeer? devicePeer;
  LocalNearbyPeer? userPeer;

  @override
  Future<LocalNearbyPeer?> waitForDevicePeer({
    required String uid,
    required String deviceId,
    Duration timeout = const Duration(milliseconds: 1500),
  }) async {
    devicePeerLookups += 1;
    return devicePeer;
  }

  @override
  Future<LocalNearbyPeer?> waitForUserPeer(
    String uid, {
    Duration timeout = const Duration(milliseconds: 1500),
  }) async {
    userPeerLookups += 1;
    return userPeer;
  }
}

class _FakeLanDiscoveryService extends Fake implements LanDiscoveryService {
  int lookupCalls = 0;
  String? lastOwnerUid;
  String? lastDeviceId;
  LanDiscoveredEndpoint? endpoint;
  bool pingSucceeds = true;
  Duration pingDelay = Duration.zero;

  @override
  final AppSignalMap<String, LanDiscoveredEndpoint> resolvedEndpoints =
      <String, LanDiscoveredEndpoint>{}.signal;

  @override
  LanDiscoveredEndpoint? resolvedEndpointForDevice(
      String ownerUid, String deviceId) {
    lookupCalls += 1;
    lastOwnerUid = ownerUid;
    lastDeviceId = deviceId;
    return endpoint;
  }

  LanDiscoveredEndpoint? cachedEndpointForDevice(
    String ownerUid,
    String deviceId, {
    Duration maxAge = LanDiscoveryService.endpointCacheTtl,
  }) {
    return endpoint;
  }

  @override
  Future<bool> pingEndpoint(
    LanDiscoveredEndpoint endpoint, {
    Duration timeout = const Duration(seconds: 2),
  }) async {
    if (pingDelay > Duration.zero) {
      await Future<void>.delayed(pingDelay);
    }
    return pingSucceeds;
  }
}

class _FakeLanDirectTransportService extends Fake
    implements LanDirectTransportService {
  bool canAttempt = false;
  bool? lastSameAccount;
  String? lastDeviceId;

  @override
  bool canAttemptDevice(DeviceModel device, {required bool sameAccount}) {
    lastSameAccount = sameAccount;
    lastDeviceId = device.id;
    return canAttempt;
  }
}

class _FakeNearbyNativeTransportService extends Fake
    implements NearbyNativeTransportService {
  bool available = false;
  int devicePeerLookups = 0;
  int userPeerLookups = 0;
  LocalNearbyPeer? devicePeer;
  LocalNearbyPeer? userPeer;
  Duration devicePeerDelay = Duration.zero;

  @override
  bool get isAvailable => available;

  @override
  Future<LocalNearbyPeer?> waitForDevicePeer({
    required String uid,
    required String deviceId,
    Duration timeout = const Duration(milliseconds: 1200),
  }) async {
    devicePeerLookups += 1;
    if (devicePeerDelay > Duration.zero) {
      await Future<void>.delayed(devicePeerDelay);
    }
    return devicePeer;
  }

  @override
  Future<LocalNearbyPeer?> waitForUserPeer(
    String uid, {
    Duration timeout = const Duration(milliseconds: 1200),
  }) async {
    userPeerLookups += 1;
    return userPeer;
  }
}

class _FakeUser extends Fake implements User {
  _FakeUser(this._uid);

  final String _uid;

  @override
  String get uid => _uid;
}

DeviceModel _sampleOwnDevice() => DeviceModel(
      id: 'device-2',
      name: 'Pixel Tablet',
      os: 'android',
      lastSeen: DateTime.now(),
      isOnline: true,
      ipAddress: '192.168.1.8',
      localNetworkPrefix: '192.168.1',
      lanDirectEnabled: true,
      lanDirectPort: 45454,
      lanDirectVersion: 1,
    );

Friend _sampleFriend() => Friend(
      id: 'friend-1',
      userId: 'me',
      friendUserId: 'friend-1',
      friendEmail: 'friend@example.com',
      friendDisplayName: 'Friend',
      addedAt: DateTime.now(),
      isOnline: true,
    );

LocalNearbyPeer _samplePeer({
  required String uid,
  required String deviceId,
  String publicKey = 'public-key',
}) =>
    LocalNearbyPeer(
      uid: uid,
      displayName: 'Nearby Peer',
      deviceId: deviceId,
      publicKey: publicKey,
      expiresAt: DateTime.now().add(const Duration(minutes: 1)),
      address: '192.168.1.9',
      port: 41541,
      visibility: uid == 'me' ? 'own_device' : 'friends',
    );

LanDiscoveredEndpoint _sampleEndpoint() => LanDiscoveredEndpoint(
      serviceName: 'Zap-device2',
      host: '192.168.1.8',
      port: 45454,
      deviceId: 'device-2',
      ownerUid: 'me',
      version: 1,
      displayName: 'Pixel Tablet',
      discoveredAt: DateTime.now(),
    );

void _registerSmartTransferFriendRouteTests({
  required SmartTransferRoutePlanner Function() planner,
  required _FakeLocalNearbyService Function() localNearbyService,
  required _FakeNearbyNativeTransportService Function()
      nearbyNativeTransportService,
}) {
  test('plans friend route as native nearby before remote', () async {
    final friend = _sampleFriend();
    nearbyNativeTransportService().available = true;
    nearbyNativeTransportService().userPeer = _samplePeer(
      uid: friend.friendUserId,
      deviceId: 'friend-device',
      publicKey: 'nearby-native',
    );

    final route = await planner().planForFriend(friend);

    expect(route.selectedRoute, SmartTransferRouteKind.nearby);
    expect(
      route.connectionSubtype,
      SmartTransferConnectionSubtype.nearbyNative,
    );
    expect(route.autoAcceptPolicy, SmartTransferAutoAcceptPolicy.manual);
    expect(route.sameAccount, isFalse);
    expect(route.sameLocalNetwork, isFalse);
    expect(route.matchedNearbyPeer, isTrue);
    expect(route.matchedUserId, friend.friendUserId);
    expect(
      route.fallbackChain,
      const <String>[SmartTransferRouteKind.remote],
    );
    expect(route.notes, contains('nearby_native_peer_matched'));
  });

  test('plans friend route as remote when no nearby peers exist', () async {
    final friend = _sampleFriend();
    nearbyNativeTransportService().available = false;
    localNearbyService().userPeer = null;

    final route = await planner().planForFriend(friend);

    expect(route.selectedRoute, SmartTransferRouteKind.remote);
    expect(
      route.connectionSubtype,
      SmartTransferConnectionSubtype.webrtcDirect,
    );
    expect(route.autoAcceptPolicy, SmartTransferAutoAcceptPolicy.manual);
    expect(route.sameAccount, isFalse);
    expect(route.sameLocalNetwork, isFalse);
    expect(route.matchedNearbyPeer, isFalse);
    expect(route.matchedUserId, friend.friendUserId);
    expect(route.fallbackChain, isEmpty);
    expect(route.notes, contains('remote_fallback'));
  });
}
