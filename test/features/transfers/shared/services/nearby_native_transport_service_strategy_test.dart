import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nearby_connections/nearby_connections.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_strategy.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/permission/service/nearby_permissions.dart';
import 'package:zap/shared/state/zap.dart';

class _User extends Fake implements User {
  @override
  String get uid => 'me';
  @override
  String? get displayName => 'Sender';
}

class _Auth extends Fake implements AuthService {
  @override
  User get currentUser => _User();
}

class _Devices extends Fake implements DeviceService {
  @override
  String get currentDeviceId => 'sender';
}

class _Permissions extends Fake implements NearbyPermissions {
  _Permissions([this.blocker = NearbyBlocker.none]);
  final NearbyBlocker blocker;
  int prompts = 0;

  @override
  Future<NearbyBlocker> request() async {
    prompts++;
    return blocker;
  }

  @override
  Future<NearbyBlocker> check() async => blocker;
}

class _Nearby extends Fake implements Nearby {
  final advertised = <Strategy>[];
  final discovered = <Strategy>[];
  final disconnected = <String>[];
  final rejected = <String>[];
  int stopDiscoveryCalls = 0;
  late void Function(String, ConnectionInfo) initiated;

  @override
  Future<bool> startAdvertising(
    String userNickName,
    Strategy strategy, {
    required OnConnectionInitiated onConnectionInitiated,
    required OnConnectionResult onConnectionResult,
    required OnDisconnected onDisconnected,
    String serviceId = '',
  }) async {
    advertised.add(strategy);
    initiated = onConnectionInitiated;
    return true;
  }

  @override
  Future<bool> startDiscovery(
    String userNickName,
    Strategy strategy, {
    required OnEndpointFound onEndpointFound,
    required OnEndpointLost onEndpointLost,
    String serviceId = '',
  }) async {
    discovered.add(strategy);
    return true;
  }

  @override
  Future<void> stopAdvertising() async {}
  @override
  Future<void> stopDiscovery() async => stopDiscoveryCalls++;
  @override
  Future<void> stopAllEndpoints() async {}
  @override
  Future<void> disconnectFromEndpoint(String endpointId) async =>
      disconnected.add(endpointId);
  @override
  Future<bool> rejectConnection(String endpointId) async {
    rejected.add(endpointId);
    return true;
  }

  @override
  Future<bool> requestConnection(
    String userNickName,
    String endpointId, {
    required void Function(String, ConnectionInfo) onConnectionInitiated,
    required void Function(String, Status) onConnectionResult,
    required void Function(String) onDisconnected,
  }) async {
    onConnectionInitiated(endpointId, ConnectionInfo('Peer', 'tok', false));
    onConnectionResult(endpointId, Status.CONNECTED);
    return true;
  }

  @override
  Future<bool> acceptConnection(String endpointId,
          {required OnPayloadReceived onPayLoadRecieved,
          OnPayloadTransferUpdate? onPayloadTransferUpdate}) async =>
      true;

  @override
  Future<int> sendFilePayload(String endpointId, String filePath) async => 1;
  @override
  Future<void> sendBytesPayload(String endpointId, Uint8List bytes) async {}
  @override
  Future<void> cancelPayload(int payloadId) async {}
}

class _Native extends NearbyNativeTransportService {
  _Native(_Nearby nearby, {super.strategy, _Permissions? permissions})
      : super(
          authService: _Auth(),
          deviceService: _Devices(),
          nearby: nearby,
          permissions: permissions ?? _Permissions(),
        );
  @override
  bool get isSupportedPlatform => true;
}

LocalNearbyPeer _peer(String address) => LocalNearbyPeer(
      uid: 'me',
      displayName: 'Phone $address',
      deviceId: 'device-$address',
      publicKey: 'nearby-native',
      expiresAt: DateTime(2100),
      address: address,
      port: 0,
      visibility: 'own_device',
    );

Future<void> _pump() => Future<void>.delayed(Duration.zero);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    await Zap.reset();
    NearbyNativeTransportServiceOutgoingOffers.debugConfirmCode =
        (code) async => true;
  });
  tearDown(() async {
    NearbyNativeTransportServiceOutgoingOffers.debugConfirmCode = null;
    await Zap.reset();
  });

  group('resolveNearbyStrategy', () {
    test('default is unchanged and ignores empty or unknown names', () {
      expect(kDefaultNearbyStrategy, Strategy.P2P_CLUSTER);
      expect(resolveNearbyStrategy(name: ''), Strategy.P2P_CLUSTER);
      expect(resolveNearbyStrategy(name: 'nonsense'), Strategy.P2P_CLUSTER);
    });

    test('names map to strategies outside release builds', () {
      expect(resolveNearbyStrategy(name: 'point_to_point'),
          Strategy.P2P_POINT_TO_POINT);
      expect(resolveNearbyStrategy(name: 'P2P_POINT_TO_POINT'),
          Strategy.P2P_POINT_TO_POINT);
      expect(resolveNearbyStrategy(name: 'star'), Strategy.P2P_STAR);
      expect(resolveNearbyStrategy(name: 'cluster'), Strategy.P2P_CLUSTER);
    });

    test('release builds ignore the override', () {
      expect(
        resolveNearbyStrategy(name: 'point_to_point', allowOverride: false),
        Strategy.P2P_CLUSTER,
      );
    });
  });

  test('default service advertises and discovers with P2P_CLUSTER', () async {
    final nearby = _Nearby();
    final service = _Native(nearby);
    await service.start();
    expect(service.strategy, Strategy.P2P_CLUSTER);
    expect(nearby.advertised, [Strategy.P2P_CLUSTER]);
    expect(nearby.discovered, [Strategy.P2P_CLUSTER]);
  });

  test('configured strategy reaches advertise and discover', () async {
    final nearby = _Nearby();
    final service = _Native(nearby, strategy: Strategy.P2P_POINT_TO_POINT);
    await service.start();
    expect(nearby.advertised, [Strategy.P2P_POINT_TO_POINT]);
    expect(nearby.discovered, [Strategy.P2P_POINT_TO_POINT]);
  });

  test('cluster keeps radios on and links open for a second peer', () async {
    final nearby = _Nearby();
    final service = _Native(nearby);
    await service.start();
    final stops = nearby.stopDiscoveryCalls;
    await service.sendFilesToPeer(_peer('a'), const []);
    await service.sendFilesToPeer(_peer('b'), const []);
    await _pump();
    expect(nearby.disconnected, isEmpty);
    expect(nearby.stopDiscoveryCalls, stops);
  });

  test('point-to-point pauses radios while linked and replaces an idle link',
      () async {
    final nearby = _Nearby();
    final service = _Native(nearby, strategy: Strategy.P2P_POINT_TO_POINT);
    await service.start();
    final stops = nearby.stopDiscoveryCalls;
    await service.sendFilesToPeer(_peer('a'), const []);
    await _pump();
    expect(nearby.stopDiscoveryCalls, stops + 1);
    await service.sendFilesToPeer(_peer('b'), const []);
    expect(nearby.disconnected, ['a']);
  });

  test('point-to-point refuses another peer while the first is mid-transfer',
      () async {
    final nearby = _Nearby();
    final service = _Native(nearby, strategy: Strategy.P2P_POINT_TO_POINT);
    await service.start();
    final file = ShareableFile(name: 'f.txt', size: 12, path: '/tmp/f.txt');
    expect(await service.sendFilesToPeer(_peer('a'), [file]), isTrue);
    expect(await service.sendFilesToPeer(_peer('b'), [file]), isFalse);
    expect(nearby.disconnected, isEmpty);
    nearby.initiated('c', ConnectionInfo('c', 'Other', true));
    expect(nearby.rejected, ['c']);
  });

  test('a denied permission is prompted for only once', () async {
    final permissions =
        _Permissions(NearbyBlocker.permissionPermanentlyDenied);
    final service = _Native(_Nearby(), permissions: permissions);
    await service.start();
    await service.start();
    expect(permissions.prompts, 1);
    expect(service.lastBlocker, NearbyBlocker.permissionPermanentlyDenied);
  });
}
