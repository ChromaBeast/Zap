import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_payload_message.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_send_result.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/shared/models/shareable_file.dart';

import 'nearby_native_hash_harness.dart';

/// Nothing leaves this device over Nearby Connections until the sender has
/// confirmed the link's code and the receiver has accepted.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late FakeNearby nearby;
  late TestNative native;
  late List<String?> codes;
  late bool? answer;

  final peer = LocalNearbyPeer(
    uid: 'friend',
    displayName: 'Ava',
    deviceId: 'ava-phone',
    publicKey: 'nearby-native',
    expiresAt: DateTime(2100),
    address: peerId,
    port: 0,
    visibility: 'nearby',
  );

  setUp(() async {
    dir = await setUpReceiver();
    nearby = FakeNearby()..peerSendsHello = true;
    native = TestNative(
      nearby,
      fileCopier: FakeCopier(),
      timings: const NearbyNativeTimings(
        hello: Duration(milliseconds: 20),
        offerAnswer: Duration(milliseconds: 100),
      ),
    );
    codes = [];
    answer = true;
    NearbyNativeTransportServiceOutgoingOffers.debugConfirmCode = (code) async {
      codes.add(code);
      expect(nearby.events, isNot(contains('file')));
      return answer;
    };
  });
  tearDown(() => tearDownReceiver(dir));

  ShareableFile file(String name) {
    final source = File('${dir.path}/$name')..writeAsBytesSync([1, 2, 3]);
    return ShareableFile(name: name, size: 3, path: source.path);
  }

  void expectNothingSent() {
    for (final type in ['file', 'file_meta', 'file_digest']) {
      expect(nearby.events, isNot(contains(type)));
    }
  }

  Matcher failsWith(NearbySendStatus status) =>
      throwsA(isA<NearbySendFailure>()
          .having((e) => e.result.status, 'status', status));

  test('shows the code, then sends what the receiver took', () async {
    nearby.answerOffer = (ids) => [ids.last];
    expect(await native.sendFilesToPeer(peer, [file('a'), file('b')]), isTrue);

    expect(codes, ['tok']);
    expect(nearby.sentOfType('file_meta').map((m) => m['fileName']), ['b']);
    final offered = nearby.sentOfType(NearbyNativeProtocol.offer).single;
    expect((offered['files'] as List), hasLength(2));
    expect(
        native.activeTransfers
            .where((t) => t.fileName == 'a')
            .map((t) => t.status),
        ['Skipped']);
  });

  test('a code that does not match sends nothing and drops the link',
      () async {
    answer = false;
    await expectLater(native.sendFilesToPeer(peer, [file('a')]),
        failsWith(NearbySendStatus.cancelled));
    expectNothingSent();
    expect(nearby.sentOfType(NearbyNativeProtocol.offerCancel), hasLength(1));
    expect(nearby.disconnected, [peerId]);
  });

  test('a receiver that declines gets nothing', () async {
    nearby.answerOffer = (_) => const [];
    await expectLater(native.sendFilesToPeer(peer, [file('a')]),
        failsWith(NearbySendStatus.rejected));
    expectNothingSent();
  });

  test('an answer that names only other files counts as declined', () async {
    nearby.answerOffer = (_) => const ['not-offered'];
    await expectLater(native.sendFilesToPeer(peer, [file('a')]),
        failsWith(NearbySendStatus.rejected));
    expectNothingSent();
  });

  test('a receiver that never answers gets nothing', () async {
    nearby.answerOffer = (_) => null;
    await expectLater(native.sendFilesToPeer(peer, [file('a')]),
        failsWith(NearbySendStatus.rejected));
    expectNothingSent();
  });

  test('an older receiver shows no code, so the sender is warned', () async {
    nearby.peerSendsHello = false;
    expect(await native.sendFilesToPeer(peer, [file('a')]), isTrue);
    expect(codes, [null]);
    expect(nearby.sentOfType(NearbyNativeProtocol.offer), isEmpty);

    answer = false;
    nearby.events.clear();
    await expectLater(native.sendFilesToPeer(peer, [file('b')]),
        failsWith(NearbySendStatus.cancelled));
    expectNothingSent();
  });

  test('a hello that arrives during the warning changes nothing', () async {
    nearby.peerSendsHello = false;
    NearbyNativeTransportServiceOutgoingOffers.debugConfirmCode = (code) async {
      codes.add(code);
      await nearby.deliver(NearbyNativeProtocol.helloMessage());
      return true;
    };
    expect(await native.sendFilesToPeer(peer, [file('a')]), isTrue);
    expect(codes, [null]);
    final meta = nearby.sentOfType('file_meta').single;
    expect(meta['sha256'], isNotNull);
    expect(meta.containsKey('hash'), isFalse);
  });

  test('long offers are split below the Nearby payload limit', () {
    final files = [
      for (var i = 0; i < 400; i += 1)
        {'transferId': 'id-$i', 'fileName': 'n' * 200, 'size': 1},
    ];
    final messages =
        NearbyNativeProtocol.offerMessages('o', files, senderUid: 'me');
    expect(messages.length, greaterThan(1));
    expect(messages.map((m) => m['last']),
        [...List.filled(messages.length - 1, false), true]);
    expect(messages.expand((m) => m['files'] as List), hasLength(400));
    for (final message in messages) {
      expect(utf8.encode(jsonEncode(message)).length, lessThan(32 * 1024));
    }
  });

  test('a file entry too long for one message is not sent', () {
    final files = [
      {'transferId': 'id', 'fileName': 'n' * (32 * 1024), 'size': 1},
    ];
    expect(
        () => NearbyNativeProtocol.offerMessages('o', files, senderUid: 'me'),
        throwsArgumentError);
  });
}
