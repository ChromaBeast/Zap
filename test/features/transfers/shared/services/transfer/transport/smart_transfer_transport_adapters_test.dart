import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_gateways.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/smart_transfer_transport_adapters.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport_models.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/services/device/device_service.dart';
import '../../../../../../support/smart_transfer_test_support.dart';

class _Auth extends Fake implements AuthService {}

class _Device extends Fake implements DeviceService {}

class _Native extends NearbyNativeTransportService {
  _Native() : super(authService: _Auth(), deviceService: _Device());

  bool available = true;
  bool success = true;
  LocalNearbyPeer? peer;
  final resolutions = <String>[];
  final sent = <LocalNearbyPeer>[];
  @override
  bool get isAvailable => available;
  @override
  Future<LocalNearbyPeer?> waitForDevicePeer(
      {required String uid,
      required String deviceId,
      Duration timeout = const Duration(milliseconds: 2500)}) async {
    resolutions.add('$uid:$deviceId');
    return peer;
  }

  @override
  Future<LocalNearbyPeer?> waitForUserPeer(String uid,
      {Duration timeout = const Duration(milliseconds: 2500)}) async {
    resolutions.add(uid);
    return peer;
  }

  @override
  Future<bool> sendFilesToPeer(LocalNearbyPeer peer, List<ShareableFile> files,
      {bool silentFailure = false}) async {
    expect(silentFailure, isTrue);
    sent.add(peer);
    return success;
  }
}

class _PreparedGateway extends FakeRemoteGateway
    implements SmartTransferPreparedRemoteGateway {
  bool enabled = true;
  DirectTransferConnection? connection;
  final committed = <DirectTransferConnection>[];
  final disposed = <DirectTransferConnection>[];
  @override
  bool get supportsPreparedDeviceConnection => enabled;
  @override
  Future<DirectTransferConnection?> prepareDeviceConnection(
          DeviceModel device) async =>
      connection;
  @override
  Future<void> sendPreparedFilesToDeviceBatch(List<ShareableFile> files,
      DeviceModel device, DirectTransferConnection connection) async {
    committed.add(connection);
  }

  @override
  Future<void> disposePreparedConnection(
      DirectTransferConnection connection) async {
    disposed.add(connection);
  }
}

class _Connection extends Fake implements DirectTransferConnection {}

class _Lan extends Fake implements LanDirectTransportService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final device = AutoTransferTarget.device(sampleDevice(), ownerUid: 'me');
  final friend = AutoTransferTarget.friend(sampleFriend());
  final peer = samplePeer(uid: 'me', deviceId: 'tablet');
  AutoTransferJob job(AutoTransferTarget target) =>
      AutoTransferJob(target: target, files: [sampleFile()]);

  test(
      'native probe resolves device and friend, and rejects unavailable service',
      () async {
    final native = _Native()..peer = peer;
    final transport =
        NearbyNativeTransferTransport(nearbyNativeTransport: native);
    expect((await transport.probe(device)).available, isTrue);
    expect((await transport.probe(friend)).metadata, same(peer));
    expect(native.resolutions, ['me:device-2', 'friend-1']);
    expect(transport.probeTimeout, const Duration(milliseconds: 2600));
    native.available = false;
    expect((await transport.probe(device)).available, isFalse);
    expect((await transport.send(job(device))).started, isFalse);
  });

  test('native peer targets require native identity; send reuses probe peer',
      () async {
    final native = _Native();
    final transport =
        NearbyNativeTransferTransport(nearbyNativeTransport: native);
    expect(
        (await transport.probe(AutoTransferTarget.nearbyPeer(peer))).available,
        isFalse);
    final nativePeer = LocalNearbyPeer(
        uid: 'me',
        displayName: 'Native',
        deviceId: 'native',
        publicKey: 'nearby-native',
        expiresAt: DateTime(2100),
        address: 'endpoint',
        port: 0,
        visibility: 'own_device');
    final target = AutoTransferTarget.nearbyPeer(nativePeer);
    final probe = await transport.probe(target);
    expect(probe.metadata, same(nativePeer));
    final result = await transport.send(job(target), probeResult: probe);
    expect(result.started, isTrue);
    expect(result.localLane, isTrue);
    native.success = false;
    expect((await transport.send(job(target))).started, isFalse);
    await transport.cancel('a');
    expect(native.sent, [nativePeer, nativePeer]);
    expect(native.activeTransfers, isEmpty);
  });

  test(
      'compat routes by device, friend or explicit peer and respects send failure',
      () async {
    final local = FakeLocalGateway();
    final transport = NearbyCompatTransferTransport(localNearbyService: local);
    expect((await transport.probe(device)).available, isFalse);
    expect((await transport.send(job(device))).started, isFalse);
    local.devicePeer = peer;
    local.userPeer = peer;
    for (final target in [
      device,
      friend,
      AutoTransferTarget.nearbyPeer(peer)
    ]) {
      final probe = await transport.probe(target);
      expect(probe.available, isTrue);
      final result = await transport.send(job(target), probeResult: probe);
      expect(result.started, isTrue);
      expect(result.localLane, isTrue);
    }
    local.sendSucceeds = false;
    expect((await transport.send(job(friend))).started, isFalse);
    expect(local.sentPeers, hasLength(4));
    await transport.cancel('a');
  });

  test(
      'remote supports device and friend while rejecting explicit nearby peers',
      () async {
    final gateway = FakeRemoteGateway();
    final transport = RemoteSendTransferTransport(remoteGateway: gateway);
    expect(transport.supportsPreparation, isFalse);
    expect(await transport.prepare(job(device)), isNull);
    for (final target in [device, friend]) {
      expect((await transport.probe(target)).available, isTrue);
      final result = await transport.send(job(target));
      expect(result.started, isTrue);
      expect(result.localLane, isFalse);
    }
    final target = AutoTransferTarget.nearbyPeer(peer);
    expect((await transport.probe(target)).failureReason,
        TransportFailureReason.unsupported);
    await expectLater(transport.send(job(target)), throwsStateError);
    expect(gateway.deviceBatchCalls, 1);
    expect(gateway.friendBatchCalls, 1);
    await transport.cancel('a');
  });

  test('prepared remote commit retains its connection and disposal releases it',
      () async {
    final gateway = _PreparedGateway();
    final transport = RemoteSendTransferTransport(remoteGateway: gateway);
    expect(transport.supportsPreparation, isTrue);
    expect(await transport.prepare(job(friend)), isNull);
    expect(await transport.prepare(job(device)), isNull);
    gateway.enabled = false;
    expect(transport.supportsPreparation, isFalse);
    expect(await transport.prepare(job(device)), isNull);
    gateway.enabled = true;
    gateway.connection = _Connection();
    final prepared = (await transport.prepare(job(device)))!;
    final result = await prepared.commit();
    expect(result.transportId, prepared.transportId);
    expect(result.started, isTrue);
    expect(result.localLane, isFalse);
    expect(gateway.committed.single, same(gateway.connection));
    await prepared.dispose();
    expect(gateway.disposed.single, same(gateway.connection));
  });

  test('LAN requires a device target', () async {
    final transport = LanSocketTransferTransport(
        lanTransport: _Lan(), lanDiscoveryService: null);
    expect(transport.supportsPreparation, isTrue);
    expect((await transport.probe(friend)).available, isFalse);
    expect(await transport.prepare(job(friend)), isNull);
    await expectLater(transport.send(job(friend)), throwsStateError);
  });

  test('compat resolves a real LAN peer instead of using a native marker',
      () async {
    final local = FakeLocalGateway();
    final transport = NearbyCompatTransferTransport(localNearbyService: local);
    final native = LocalNearbyPeer(
      uid: 'me',
      displayName: 'Native',
      deviceId: 'tablet',
      publicKey: 'nearby-native',
      expiresAt: DateTime(2100),
      address: 'native-endpoint',
      port: 0,
      visibility: 'own_device',
    );
    final target = AutoTransferTarget.nearbyPeer(native);
    expect((await transport.probe(target)).available, isFalse);
    expect((await transport.send(job(target))).started, isFalse);
    expect(local.sentPeers, isEmpty);
    local.devicePeer = peer;
    final probe = await transport.probe(target);
    expect(probe.metadata, same(peer));
    expect((await transport.send(job(target), probeResult: probe)).started,
        isTrue);
    expect(local.sentPeers.single, same(peer));
  });

  test('remote accepts nearby targets only with a matching trusted identity',
      () async {
    final gateway = FakeRemoteGateway();
    final transport = RemoteSendTransferTransport(remoteGateway: gateway);
    final trusted = AutoTransferTarget.nearbyPeer(
      samplePeer(uid: 'me', deviceId: 'device-2'),
      device: sampleDevice(),
    );
    expect((await transport.probe(trusted)).available, isTrue);
    expect((await transport.send(job(trusted))).localLane, isFalse);
    expect(gateway.deviceBatchCalls, 1);
    expect(() => AutoTransferTarget.nearbyPeer(peer, device: sampleDevice()),
        throwsArgumentError);
    expect(() => AutoTransferTarget.nearbyPeer(peer, friend: sampleFriend()),
        throwsArgumentError);
  });
}
