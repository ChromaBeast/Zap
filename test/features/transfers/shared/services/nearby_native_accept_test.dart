import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nearby_connections/nearby_connections.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/shared/state/zap.dart';

import 'nearby_native_hash_harness.dart';

/// Nearby Connections lets any device connect, and the sender names its own
/// account in file_meta, so a claimed identity alone never saves a file.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late FakeNearby nearby;
  late TestNative native;
  late List<String> prompts;
  final content = List<int>.generate(2048, (i) => i % 251);

  setUp(() async {
    dir = await setUpReceiver();
    nearby = FakeNearby();
    native = TestNative(nearby, fileCopier: FakeCopier());
    prompts = <String>[];
    final accept =
        NearbyNativeTransportServiceIncomingAccept.debugAcceptPrompt!;
    NearbyNativeTransportServiceIncomingAccept.debugAcceptPrompt = (file) {
      prompts.add(file.name);
      return accept(file);
    };
    await native.start();
    nearby.initiated(peerId, ConnectionInfo('Peer', 'tok', true));
  });
  tearDown(() async {
    NearbyNativeTransportServiceIncomingAccept.debugAcceptPrompt = null;
    await Zap.reset();
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  Future<Map<String, dynamic>> receive(int payloadId, String name,
      {String senderUid = 'me'}) async {
    final uri = (File('${dir.path}/$name.tmp')..writeAsBytesSync(content)).path;
    await nearby.deliver({
      'type': 'file_meta',
      'payloadId': payloadId,
      'transferId': 'tid-$payloadId',
      'fileName': name,
      'size': content.length,
      'sha256': sha256Hex(content),
      'senderUid': senderUid,
      'senderDeviceId': 'peer-device',
    });
    await nearby.deliverFile(payloadId, uri, content.length);
    return waitFor(() => nearby
        .sentOfType('file_result')
        .where((m) => m['payloadId'] == payloadId)
        .firstOrNull);
  }

  File saved(String name) => File('${dir.path}/inbox/$name');

  test('claiming this account still asks before saving', () async {
    final result = await receive(7, 'first.bin');

    expect(prompts, ['first.bin']);
    expect(result['status'], 'completed');
    expect(saved('first.bin').existsSync(), isTrue);
  });

  test('a declined prompt keeps nothing', () async {
    NearbyNativeTransportServiceIncomingAccept.debugAcceptPrompt =
        (file) async {
      prompts.add(file.name);
      return null;
    };

    final result = await receive(7, 'unwanted.bin');

    expect(prompts, ['unwanted.bin']);
    expect(result['status'], isNot('completed'));
    expect(saved('unwanted.bin').existsSync(), isFalse);
  });

  test('a sender that is not this account or a friend is refused unasked',
      () async {
    final result = await receive(7, 'stranger.bin', senderUid: 'stranger');

    expect(prompts, isEmpty);
    expect(result['status'], isNot('completed'));
    expect(saved('stranger.bin').existsSync(), isFalse);
  });

  test('one approval covers the rest of that connection only', () async {
    await receive(7, 'a.bin');
    await receive(8, 'b.bin');
    expect(prompts, ['a.bin']);
    expect(saved('b.bin').existsSync(), isTrue);

    nearby.disconnect(peerId);
    nearby.initiated(peerId, ConnectionInfo('Peer', 'tok', true));
    await receive(9, 'c.bin');
    expect(prompts, ['a.bin', 'c.bin']);
  });
}
