import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_secure_channel.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/shared/models/shareable_file.dart';

import 'lan_loopback_harness.dart';

/// LAN Direct only moves files between devices that can read the account's
/// own device key, and nothing on the wire is readable by anyone else.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late LanLoopback lan;

  setUp(() async => lan = await LanLoopback.start());
  tearDown(() async => lan.dispose());

  Future<ShareableFile> outgoing(String name, List<int> bytes) async {
    final file = File('${lan.directory.path}/outbox/$name');
    await file.create(recursive: true);
    await file.writeAsBytes(bytes);
    return ShareableFile(name: name, size: bytes.length, path: file.path);
  }

  bool containsBytes(List<int> haystack, List<int> needle) {
    outer:
    for (var i = 0; i + needle.length <= haystack.length; i++) {
      for (var j = 0; j < needle.length; j++) {
        if (haystack[i + j] != needle[j]) continue outer;
      }
      return true;
    }
    return false;
  }

  test('a sender that claims the owner uid without a proof is refused',
      () async {
    final peer = await lan.openRaw();
    final reply = await peer.hello(withAuth: false);

    expect(reply['accepted'], isFalse);
    expect(reply['reason'], 'lan_auth_required');
    expect(lan.receiver.activeTransfers, isEmpty);
  });

  test('a sender with the wrong key is dropped before any file', () async {
    final peer = await lan.authenticate(key: LanDirectAuth.newKey());

    await expectLater(peer.read(), throwsA(isA<StateError>()));
    expect(lan.receiver.activeTransfers, isEmpty);
    expect(
        Directory(lan.inbox).existsSync() &&
            Directory(lan.inbox).listSync().whereType<File>().isNotEmpty,
        isFalse);
  });

  test('stopping hosting ends connections it had already admitted', () async {
    final peer = await lan.connectRaw();
    await lan.receiver.stopHosting();
    await expectLater(peer.read(), throwsA(isA<StateError>()));
  });

  test('removing a device changes the key and ends open connections', () async {
    // The device list was loaded before the service started listening to it.
    lan.receiver.onInit();
    final before = lan.receiver.localAuthKey;
    final peer = await lan.connectRaw();

    lan.receiverDevices.clear();

    await expectLater(peer.read(), throwsA(isA<StateError>()));
    expect(lan.receiver.localAuthKey, isNot(before));
  });

  test('bytes that arrived before sign-out are not saved after it', () async {
    final hold = lan.storage.hold = Completer<void>();
    final peer = await lan.connectRaw();
    final bytes = utf8.encode('for the previous account');
    peer.send({
      'type': 'file_offer',
      'transferId': 'late',
      'fileName': 'late.txt',
      'size': bytes.length,
      'sha256': sha256.convert(bytes).toString(),
    });
    peer.socket.add(bytes);
    await peer.socket.flush();
    await Future<void>.delayed(const Duration(milliseconds: 200));

    await lan.receiver.stopHosting();
    hold.complete();
    await Future<void>.delayed(const Duration(milliseconds: 300));

    expect(File('${lan.inbox}/late.txt').existsSync(), isFalse);
  });

  test('every hosting start uses a new key', () async {
    final before = lan.receiver.localAuthKey;
    await lan.receiver.stopHosting();
    await lan.receiver.startHosting();
    expect(lan.receiver.localAuthKey, isNot(before));
  });

  test('one address cannot pile up unproven connections', () async {
    for (var i = 0;
        i < LanDirectTransportService.maxUnauthenticatedPerAddress;
        i++) {
      await lan.openRaw();
    }
    final extra = await lan.openRaw();
    await expectLater(extra.hello(), throwsA(isA<StateError>()));
  });

  test('a device without a published key is never tried', () {
    final target = lan.target;
    expect(lan.sender.canAttemptDevice(target, sameAccount: true), isTrue);
    final keyless = lan.targetWithKey('');
    expect(lan.sender.canAttemptDevice(keyless, sameAccount: true), isFalse);
  });

  test('a receiver that cannot prove the key is offered nothing', () async {
    // Anyone on the Wi-Fi can answer on the advertised port.
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(server.close);
    final frames = <Map<String, dynamic>>[];
    server.listen((socket) {
      final peer = RawLanPeer(socket);
      () async {
        try {
          await peer.acceptSender(LanDirectAuth.newKey());
          peer.send({'accepted': true, 'senderDeviceId': 'receiver'});
          while (true) {
            frames.add(await peer.read());
          }
        } on Object {
          // The sender hung up, as it should.
        }
      }();
    });

    final sent = await lan.sender.sendFilesToDevice(lan.targetOn(server.port),
        [await outgoing('private.txt', utf8.encode('not for you'))]);

    expect(sent, isFalse);
    expect(frames, isEmpty);
  });

  test('file names and contents never cross the wire in the clear', () async {
    // A relay between the two devices records every byte the sender writes.
    final relay = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(relay.close);
    final wire = <int>[];
    relay.listen((client) async {
      final upstream =
          await Socket.connect(InternetAddress.loopbackIPv4, lan.port);
      client.listen((data) {
        wire.addAll(data);
        upstream.add(data);
      }, onDone: upstream.close, onError: (Object _) => upstream.destroy());
      upstream.listen(client.add,
          onDone: client.close, onError: (Object _) => client.destroy());
    });
    final secret = utf8.encode('the launch is on the fourteenth' * 50);

    final sent = await lan.sender.sendFilesToDevice(
        lan.targetOn(relay.port), [await outgoing('launch-plan.txt', secret)]);

    expect(sent, isTrue);
    expect(await File('${lan.inbox}/launch-plan.txt').readAsBytes(), secret);
    expect(wire, isNotEmpty);
    expect(containsBytes(wire, utf8.encode('the launch is on')), isFalse);
    expect(containsBytes(wire, utf8.encode('launch-plan')), isFalse);
  });

  group('LAN records', () {
    Future<List<int>> roundTrip(Uint8List key, List<int> wire) async {
      final out = <int>[];
      final errors = <Object>[];
      final opener = LanRecordOpener(LanDirectAuth.newCipher(key),
          onPlain: out.addAll, onError: errors.add);
      opener.add(Uint8List.fromList(wire));
      await opener.idle;
      opener.dispose();
      if (errors.isNotEmpty) throw errors.first;
      return out;
    }

    Future<List<int>> seal(Uint8List key, List<List<int>> chunks) async {
      final wire = <int>[];
      final sealer = LanRecordSealer(LanDirectAuth.newCipher(key), wire.addAll);
      chunks.forEach(sealer.add);
      await sealer.drain();
      sealer.dispose();
      return wire;
    }

    test('round-trip in order, across the record size', () async {
      final key = LanDirectAuth.newKey();
      final big =
          List<int>.generate(lanRecordMaxPlainBytes + 5, (i) => i % 251);
      final wire = await seal(key, [utf8.encode('hi'), big]);
      expect(await roundTrip(key, wire), [...utf8.encode('hi'), ...big]);
    });

    test('a flipped bit or the wrong key fails the stream', () async {
      final key = LanDirectAuth.newKey();
      final wire = await seal(key, [utf8.encode('hello')]);
      final tampered = List<int>.of(wire)..[10] ^= 1;
      await expectLater(roundTrip(key, tampered), throwsA(anything));
      await expectLater(
          roundTrip(LanDirectAuth.newKey(), wire), throwsA(anything));
    });

    test('records cannot be replayed or reordered', () async {
      final key = LanDirectAuth.newKey();
      final first = await seal(key, [utf8.encode('one')]);
      // The second record of a fresh stream reuses no nonce of the first.
      await expectLater(
          roundTrip(key, [...first, ...first]), throwsA(anything));
    });

    test('the mDNS owner tag is stable and does not reveal the uid', () {
      final tag = LanDirectAuth.ownerTag('owner-uid-123');
      expect(tag, LanDirectAuth.ownerTag('owner-uid-123'));
      expect(tag, isNot(contains('owner-uid-123')));
      expect(tag, isNot(LanDirectAuth.ownerTag('someone-else')));
    });

    test('proofs depend on the direction and the device pair', () {
      final key = LanDirectAuth.newKey();
      final client = LanDirectAuth.newNonce();
      final server = LanDirectAuth.newNonce();
      Uint8List proof(String label, String target) => LanDirectAuth.proof(key,
          label: label,
          clientNonce: client,
          serverNonce: server,
          senderDeviceId: 'a',
          targetDeviceId: target);
      final receiver = proof(LanDirectAuth.receiverLabel, 'b');
      expect(
          LanDirectAuth.proofMatches(receiver, base64Encode(receiver)), isTrue);
      expect(
          LanDirectAuth.proofMatches(
              receiver, base64Encode(proof(LanDirectAuth.senderLabel, 'b'))),
          isFalse);
      expect(
          LanDirectAuth.proofMatches(
              receiver, base64Encode(proof(LanDirectAuth.receiverLabel, 'c'))),
          isFalse);
      expect(LanDirectAuth.proofMatches(receiver, 'not base64!'), isFalse);
    });
  });
}
