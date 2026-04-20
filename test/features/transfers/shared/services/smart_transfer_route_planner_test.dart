import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/lan_discovery_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_route_models.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_route_planner.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/services/device/device_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SmartTransferRoutePlanner', () {
    late _FakeAuthService authService;
    late _FakeDeviceService deviceService;
    late _FakeLocalNearbyService localNearbyService;
    late _FakeLanDiscoveryService lanDiscoveryService;
    late _FakeLanDirectTransportService lanDirectTransportService;
    late _FakeNearbyNativeTransportService nearbyNativeTransportService;
    late SmartTransferRoutePlanner planner;

    setUp(() {
      Get.testMode = true;
      authService = _FakeAuthService(uid: 'me');
      deviceService = _FakeDeviceService();
      localNearbyService = _FakeLocalNearbyService();
      lanDiscoveryService = _FakeLanDiscoveryService();
      lanDirectTransportService = _FakeLanDirectTransportService();
      nearbyNativeTransportService = _FakeNearbyNativeTransportService();

      planner = SmartTransferRoutePlanner(
        authService: authService,
        deviceService: deviceService,
        localNearbyService: localNearbyService,
        lanDiscoveryService: lanDiscoveryService,
        lanDirectTransportService: lanDirectTransportService,
        nearbyNativeTransportService: nearbyNativeTransportService,
      );
    });

    tearDown(() {
      Get.reset();
    });

    test(
        'selects LAN socket for same-account device when NSD endpoint resolves',
        () async {
      final device = _sampleOwnDevice();
      deviceService.sameLocalNetwork = true;
      lanDirectTransportService.canAttempt = true;
      lanDiscoveryService.endpoint = _sampleEndpoint();
      nearbyNativeTransportService.available = true;

      final route = await planner.planForDevice(device);

      expect(route.selectedRoute, SmartTransferRouteKind.lan);
      expect(route.connectionSubtype, SmartTransferConnectionSubtype.lanSocket);
      expect(route.autoAcceptPolicy, SmartTransferAutoAcceptPolicy.automatic);
      expect(route.sameAccount, isTrue);
      expect(route.sameLocalNetwork, isTrue);
      expect(route.matchedDeviceId, device.id);
      expect(route.matchedNearbyPeer, isFalse);
      expect(
        route.fallbackChain,
        const <String>[
          SmartTransferRouteKind.nearby,
          SmartTransferRouteKind.remote,
        ],
      );
      expect(route.notes, contains('same_account'));
      expect(route.notes, contains('same_local_network'));
      expect(route.notes, contains('lan_direct_capable'));
      expect(route.notes, contains('lan_discovery_resolved'));
      expect(lanDiscoveryService.lookupCalls, 1);
      expect(lanDiscoveryService.lastOwnerUid, 'me');
      expect(lanDiscoveryService.lastDeviceId, device.id);
      expect(lanDirectTransportService.lastSameAccount, isTrue);
      expect(lanDirectTransportService.lastDeviceId, device.id);
    });

    test('falls past LAN to native nearby when NSD endpoint is unavailable',
        () async {
      final device = _sampleOwnDevice();
      deviceService.sameLocalNetwork = true;
      lanDirectTransportService.canAttempt = true;
      lanDiscoveryService.endpoint = null;
      nearbyNativeTransportService.available = true;
      nearbyNativeTransportService.devicePeer = _samplePeer(
        uid: 'me',
        deviceId: device.id,
        publicKey: 'nearby-native',
      );

      final route = await planner.planForDevice(device);

      expect(route.selectedRoute, SmartTransferRouteKind.nearby);
      expect(
        route.connectionSubtype,
        SmartTransferConnectionSubtype.nearbyNative,
      );
      expect(route.autoAcceptPolicy, SmartTransferAutoAcceptPolicy.automatic);
      expect(route.sameAccount, isTrue);
      expect(route.sameLocalNetwork, isTrue);
      expect(route.matchedNearbyPeer, isTrue);
      expect(route.matchedDeviceId, device.id);
      expect(route.matchedUserId, 'me');
      expect(
        route.fallbackChain,
        const <String>[SmartTransferRouteKind.remote],
      );
      expect(route.notes, contains('nearby_native_peer_matched'));
      expect(nearbyNativeTransportService.devicePeerLookups, 1);
      expect(localNearbyService.devicePeerLookups, 0);
    });

    test(
        'falls past LAN to compat nearby when NSD and native nearby are unavailable',
        () async {
      final device = _sampleOwnDevice();
      deviceService.sameLocalNetwork = true;
      lanDirectTransportService.canAttempt = true;
      lanDiscoveryService.endpoint = null;
      nearbyNativeTransportService.available = false;
      localNearbyService.devicePeer = _samplePeer(
        uid: 'me',
        deviceId: device.id,
      );

      final route = await planner.planForDevice(device);

      expect(route.selectedRoute, SmartTransferRouteKind.nearby);
      expect(
        route.connectionSubtype,
        SmartTransferConnectionSubtype.nearbyCompat,
      );
      expect(route.autoAcceptPolicy, SmartTransferAutoAcceptPolicy.automatic);
      expect(route.sameAccount, isTrue);
      expect(route.sameLocalNetwork, isTrue);
      expect(route.matchedNearbyPeer, isTrue);
      expect(route.matchedDeviceId, device.id);
      expect(route.matchedUserId, 'me');
      expect(
        route.fallbackChain,
        const <String>[SmartTransferRouteKind.remote],
      );
      expect(route.notes, contains('nearby_compat_peer_matched'));
      expect(localNearbyService.devicePeerLookups, 1);
    });

    test('falls to remote when NSD is unavailable and no local peers are found',
        () async {
      final device = _sampleOwnDevice();
      deviceService.sameLocalNetwork = true;
      lanDirectTransportService.canAttempt = true;
      lanDiscoveryService.endpoint = null;
      nearbyNativeTransportService.available = true;
      nearbyNativeTransportService.devicePeer = null;
      localNearbyService.devicePeer = null;

      final route = await planner.planForDevice(device);

      expect(route.selectedRoute, SmartTransferRouteKind.remote);
      expect(
        route.connectionSubtype,
        SmartTransferConnectionSubtype.webrtcDirect,
      );
      expect(route.autoAcceptPolicy, SmartTransferAutoAcceptPolicy.automatic);
      expect(route.sameAccount, isTrue);
      expect(route.sameLocalNetwork, isTrue);
      expect(route.matchedDeviceId, device.id);
      expect(route.matchedUserId, 'me');
      expect(route.matchedNearbyPeer, isFalse);
      expect(route.fallbackChain, isEmpty);
      expect(route.notes, contains('remote_fallback'));
      expect(nearbyNativeTransportService.devicePeerLookups, 1);
      expect(localNearbyService.devicePeerLookups, 1);
    });

    test(
        'does not select LAN when same local network hint is false even if NSD resolves',
        () async {
      final device = _sampleOwnDevice();
      deviceService.sameLocalNetwork = false;
      lanDirectTransportService.canAttempt = false;
      lanDiscoveryService.endpoint = _sampleEndpoint();
      nearbyNativeTransportService.available = false;
      localNearbyService.devicePeer = null;

      final route = await planner.planForDevice(device);

      expect(route.selectedRoute, SmartTransferRouteKind.remote);
      expect(
        route.connectionSubtype,
        SmartTransferConnectionSubtype.webrtcDirect,
      );
      expect(route.sameAccount, isTrue);
      expect(route.sameLocalNetwork, isFalse);
      expect(route.notes, isNot(contains('same_local_network')));
      expect(route.notes, contains('remote_fallback'));
    });

    test('plans friend route as native nearby before remote', () async {
      final friend = _sampleFriend();
      nearbyNativeTransportService.available = true;
      nearbyNativeTransportService.userPeer = _samplePeer(
        uid: friend.friendUserId,
        deviceId: 'friend-device',
        publicKey: 'nearby-native',
      );

      final route = await planner.planForFriend(friend);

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
      nearbyNativeTransportService.available = false;
      localNearbyService.userPeer = null;

      final route = await planner.planForFriend(friend);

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
  });
}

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

  @override
  LanDiscoveredEndpoint? resolvedEndpointForDevice(
      String ownerUid, String deviceId) {
    lookupCalls += 1;
    lastOwnerUid = ownerUid;
    lastDeviceId = deviceId;
    return endpoint;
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

  @override
  bool get isAvailable => available;

  @override
  Future<LocalNearbyPeer?> waitForDevicePeer({
    required String uid,
    required String deviceId,
    Duration timeout = const Duration(milliseconds: 1200),
  }) async {
    devicePeerLookups += 1;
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
