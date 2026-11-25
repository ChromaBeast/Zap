import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/auto_transfer_orchestrator.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/smart_transfer_transport_adapters.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport_models.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/services/device/device_service.dart';

import '../../../../../../support/smart_transfer_test_support.dart';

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
    subscription = server.listen((socket) {
      final buffer = <int>[];
      socket.listen((bytes) {
        buffer.addAll(bytes);
        while (buffer.length >= 4) {
          final length =
              ByteData.sublistView(Uint8List.fromList(buffer)).getUint32(0);
          if (buffer.length < length + 4) return;
          final frame =
              jsonDecode(utf8.decode(buffer.sublist(4, length + 4))) as Map;
          buffer.removeRange(0, length + 4);
          if (frame['type'] == 'hello') {
            final payload = utf8.encode(
                jsonEncode({'accepted': true, 'senderDeviceId': 'device-2'}));
            final header = ByteData(4)..setUint32(0, payload.length);
            socket.add(header.buffer.asUint8List());
            socket.add(payload);
          } else if (frame['type'] == 'file_offer') {
            // Simulate loss after the batch has offered a file.
            socket.destroy();
          }
        }
      }, onError: (Object _) {}, onDone: socket.destroy);
    });
    final device = DeviceModel(
        id: 'device-2',
        name: 'Receiver',
        os: 'windows',
        lastSeen: DateTime.now(),
        isOnline: true,
        ipAddress: '127.0.0.1',
        lanDirectPort: server.port,
        lanDirectEnabled: true);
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
