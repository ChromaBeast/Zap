import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nearby_connections/nearby_connections.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_payload_message.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/auto_transfer_orchestrator.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/smart_transfer_transport_adapters.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport_models.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/zap.dart';

import '../../../../../../support/smart_transfer_test_support.dart';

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

class _Nearby extends Fake implements Nearby {
  bool connectFailure = false;
  bool metadataFailure = false;
  int? failFileAt;
  int fileCalls = 0;
  int metadataCalls = 0;

  @override
  Future<bool> requestConnection(
    String userNickName,
    String endpointId, {
    required void Function(String, ConnectionInfo) onConnectionInitiated,
    required void Function(String, Status) onConnectionResult,
    required void Function(String) onDisconnected,
  }) async {
    if (connectFailure) throw StateError('Unavailable endpoint');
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
  Future<void> disconnectFromEndpoint(String endpointId) async {}

  @override
  Future<int> sendFilePayload(String endpointId, String filePath) async {
    fileCalls++;
    if (fileCalls == failFileAt) throw StateError('File payload failed');
    return fileCalls;
  }

  @override
  Future<void> sendBytesPayload(String endpointId, Uint8List bytes) async {
    // The capability hello sent on connect is not file metadata.
    final type = (jsonDecode(utf8.decode(bytes)) as Map)['type'];
    if (type == NearbyNativeProtocol.hello) return;
    metadataCalls++;
    if (metadataFailure) throw StateError('Metadata failed after payload');
  }

  @override
  Future<void> cancelPayload(int payloadId) async {}
}

class _Native extends NearbyNativeTransportService {
  _Native(_Nearby nearby)
      : super(
          authService: _Auth(),
          deviceService: _Devices(),
          nearby: nearby,
          timings: const NearbyNativeTimings(hello: Duration(milliseconds: 20)),
        );
  @override
  bool get isSupportedPlatform => true;
  @override
  bool get isAvailable => true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final peer = LocalNearbyPeer(
    uid: 'me',
    displayName: 'Native tablet',
    deviceId: 'device-2',
    publicKey: 'nearby-native',
    expiresAt: DateTime(2100),
    address: 'endpoint',
    port: 0,
    visibility: 'own_device',
  );
  final job = AutoTransferJob(
    target: AutoTransferTarget.nearbyPeer(peer, device: sampleDevice()),
    files: [sampleFile(), sampleFile()],
  );
  late _Nearby nearby;
  late _Native native;
  late FakeRemoteGateway remote;
  setUp(() {
    Zap.reset();
    nearby = _Nearby();
    native = _Native(nearby);
    remote = FakeRemoteGateway();
    NearbyNativeTransportServiceOutgoingOffers.debugConfirmCode =
        (code) async => true;
  });
  tearDown(() async {
    NearbyNativeTransportServiceOutgoingOffers.debugConfirmCode = null;
    for (final transfer in native.activeTransfers.toList()) {
      await native.cancelTransfer(transfer.id);
    }
    Zap.reset();
  });
  Future<AutoTransferResult> send() => AutoTransferOrchestrator(transports: [
        NearbyNativeTransferTransport(nearbyNativeTransport: native),
        RemoteSendTransferTransport(remoteGateway: remote),
      ]).send(job);

  test('native connection failure before payload safely falls back', () async {
    nearby.connectFailure = true;
    final result = await send();
    expect(result.execution.localLane, isFalse);
    expect(nearby.fileCalls, 0);
    expect(remote.deviceBatchCalls, 1);
  });

  test('a code the sender does not confirm sends nothing on any route',
      () async {
    NearbyNativeTransportServiceOutgoingOffers.debugConfirmCode =
        (code) async => false;
    final result = await send();
    expect(result.execution.terminalFailure, isTrue);
    expect(nearby.fileCalls, 0);
    expect(remote.deviceBatchCalls, 0);
  });

  test('native second file throws after first was sent; no remote resend',
      () async {
    nearby.failFileAt = 2;
    final result = await send();
    expect(nearby.fileCalls, 2);
    expect(nearby.metadataCalls, 1);
    expect(result.execution.started, isFalse);
    expect(result.execution.terminalFailure, isTrue);
    expect(remote.deviceBatchCalls, 0);
  });

  test('native metadata throws after payload submission; no remote resend',
      () async {
    nearby.metadataFailure = true;
    final result = await send();
    expect(nearby.fileCalls, 1);
    expect(result.execution.terminalFailure, isTrue);
    expect(remote.deviceBatchCalls, 0);
  });

  test('native first payload call throws with uncertain delivery; no resend',
      () async {
    nearby.failFileAt = 1;
    final result = await send();
    expect(nearby.fileCalls, 1);
    expect(result.execution.terminalFailure, isTrue);
    expect(remote.deviceBatchCalls, 0);
  });
}
