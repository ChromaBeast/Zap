import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_secure_channel.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/auto_transfer_orchestrator.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/smart_transfer_transport_adapters.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport_models.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/services/device/device_service.dart';

import '../../../../../../support/smart_transfer_test_support.dart';
import '../../lan_loopback_harness.dart' show RawLanPeer;

class _User extends Fake implements User {
  @override
  String get uid => 'me';
}

class _Auth extends Fake implements AuthService {
  @override
  User? get currentUser => _User();
}

class _FirebaseAuth extends Fake implements FirebaseAuth {}

class _Database extends Fake implements FirebaseDatabase {}

class _Devices extends DeviceService {
  _Devices() : super(auth: _FirebaseAuth(), db: _Database());
  @override
  bool isLikelySameLocalNetwork(DeviceModel? device) => true;
  @override
  String? get currentDeviceId => 'sender';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ServerSocket server;
  late StreamSubscription<Socket> subscription;
  late LanSocketTransferTransport transport;
  late AutoTransferJob job;
  late Directory directory;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('zap-lan-safety');
    final file =
        await File('${directory.path}/sample.txt').writeAsString('hello');
    server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final key = LanDirectAuth.newKey();
    subscription = server.listen((socket) {
      final peer = RawLanPeer(socket);
      () async {
        try {
          await peer.acceptSender(key);
          peer.send({'accepted': true, 'senderDeviceId': 'device-2'});
          await peer.read(); // file_offer
        } on Object {
          // The sender gave up; nothing to answer.
        }
        // Simulate loss after the batch has offered a file.
        socket.destroy();
      }();
    });
    final device = DeviceModel(
        id: 'device-2',
        name: 'Receiver',
        os: 'windows',
        lastSeen: DateTime.now(),
        isOnline: true,
        ipAddress: '127.0.0.1',
        lanDirectPort: server.port,
        lanDirectEnabled: true,
        lanDirectKey: base64Encode(key));
    // The receiver drops every connection after the offer, so each retry
    // fails the same way; keep the retries but not the production back-off.
    final service = LanDirectTransportService(
        authService: _Auth(), deviceService: _Devices())
      ..retryDelays = const [
        Duration(milliseconds: 10),
        Duration(milliseconds: 10),
        Duration(milliseconds: 10),
      ];
    transport = LanSocketTransferTransport(
        lanTransport: service, lanDiscoveryService: null);
    job = AutoTransferJob(
        target: AutoTransferTarget.nearbyPeer(
            samplePeer(uid: 'me', deviceId: device.id),
            device: device),
        files: [ShareableFile(name: 'sample.txt', path: file.path, size: 5)]);
  });

  tearDown(() async {
    await subscription.cancel();
    await server.close();
    await directory.delete(recursive: true);
  });

  test('a started LAN batch stops remote fallback', () async {
    final remote = FakeRemoteGateway();
    final result = await AutoTransferOrchestrator(transports: [
      transport,
      RemoteSendTransferTransport(remoteGateway: remote)
    ]).send(job);
    expect(result.execution.terminalFailure, isTrue);
    expect(remote.deviceBatchCalls, 0);
  });

  test('a LAN connection failure before sending still falls back', () async {
    await subscription.cancel();
    await server.close();
    final remote = FakeRemoteGateway();
    final result = await AutoTransferOrchestrator(transports: [
      transport,
      RemoteSendTransferTransport(remoteGateway: remote)
    ]).send(job);
    expect(result.localLane, isFalse);
    expect(remote.deviceBatchCalls, 1);
  });

  test('a prepared LAN batch reports terminal failure after starting',
      () async {
    final route = await transport.prepare(job);
    expect(route, isNotNull);
    final result = await route!.commit();
    expect(result.terminalFailure, isTrue);
    expect(result.started, isFalse);
    await route.dispose();
  });
}
