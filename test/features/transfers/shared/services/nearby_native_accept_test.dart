import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nearby_connections/nearby_connections.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_payload_message.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/admission/transfer_admission_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog.dart';

import 'nearby_native_hash_harness.dart';

class _Friends extends Fake implements FriendsService {
  _Friends(List<String> ids)
      : friends = ids
            .map((id) => Friend(
                  id: id,
                  userId: 'me',
                  friendUserId: id,
                  friendEmail: '$id@example.com',
                  friendDisplayName: id,
                  addedAt: DateTime(2026),
                ))
            .toList()
            .signal;

  @override
  final AppSignalList<Friend> friends;
}

/// Nearby Connections lets any device connect, and the sender names its own
/// account in file_meta, so a claimed identity alone never saves a file.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late FakeNearby nearby;
  late FakeCopier copier;
  late TestNative native;
  late List<List<String>> prompts;
  late List<String?> codes;
  final content = List<int>.generate(2048, (i) => i % 251);

  void connect() =>
      nearby.initiated(peerId, ConnectionInfo('Peer', 'A1B2C', true));

  setUp(() async {
    dir = await setUpReceiver();
    nearby = FakeNearby();
    copier = FakeCopier();
    native = TestNative(
      nearby,
      fileCopier: copier,
      timings: const NearbyNativeTimings(
        promptGather: Duration(milliseconds: 20),
        fileMeta: Duration(milliseconds: 60),
        payloadStart: Duration(milliseconds: 200),
      ),
    );
    prompts = [];
    codes = [];
    final accept =
        NearbyNativeTransportServiceIncomingAccept.debugAcceptPrompt!;
    NearbyNativeTransportServiceIncomingAccept.debugAcceptPrompt =
        (files, code) {
      prompts.add([for (final file in files) file.name]);
      codes.add(code);
      return accept(files, code);
    };
    await native.start();
    connect();
  });
  tearDown(() => tearDownReceiver(dir));

  void decline() {
    NearbyNativeTransportServiceIncomingAccept.debugAcceptPrompt =
        (files, code) async {
      prompts.add([for (final file in files) file.name]);
      return null;
    };
  }

  String payload(String name) =>
      (File('${dir.path}/$name.tmp')..writeAsBytesSync(content)).path;

  Map<String, dynamic> meta(int payloadId, String name,
          {String senderUid = 'me', String? relativePath, int? size}) =>
      {
        'type': 'file_meta',
        'payloadId': payloadId,
        'transferId': 'tid-$payloadId',
        'fileName': name,
        if (relativePath != null) 'relativePath': relativePath,
        'size': size ?? content.length,
        'sha256': sha256Hex(content),
        'senderUid': senderUid,
      };

  Future<Map<String, dynamic>> result(int payloadId) =>
      waitFor(() => nearby
          .sentOfType('file_result')
          .where((m) => m['payloadId'] == payloadId)
          .firstOrNull);

  Future<Map<String, dynamic>> receive(int payloadId, String name,
      {String senderUid = 'me', String? relativePath, int? size}) async {
    await nearby.deliver(meta(payloadId, name,
        senderUid: senderUid, relativePath: relativePath, size: size));
    await nearby.deliverFile(payloadId, payload(name), content.length);
    return result(payloadId);
  }

  File saved(String name) => File('${dir.path}/inbox/$name');

  Future<Map<String, dynamic>> offer(List<Map<String, dynamic>> files,
      {String senderUid = 'me'}) async {
    for (final message in NearbyNativeProtocol.offerMessages('offer-1', files,
        senderUid: senderUid)) {
      await nearby.deliver(message);
    }
    return waitFor(
        () => nearby.sentOfType(NearbyNativeProtocol.offerAnswer).firstOrNull);
  }

  Map<String, dynamic> offered(int payloadId, String name) => {
        'transferId': 'tid-$payloadId',
        'fileName': name,
        'size': content.length,
      };

  group('a file without an offer', () {
    test('claiming this account still asks before saving', () async {
      final sent = await receive(7, 'first.bin');

      expect(prompts, [
        ['first.bin']
      ]);
      expect(codes, [null]);
      expect(sent['status'], 'completed');
      expect(saved('first.bin').existsSync(), isTrue);
    });

    test('a declined prompt keeps nothing and shows no transfer', () async {
      decline();
      final sent = await receive(7, 'unwanted.bin');

      expect(prompts, [
        ['unwanted.bin']
      ]);
      expect(sent['status'], 'failed');
      await waitFor(() => copier.discarded.isNotEmpty ? true : null);
      expect(saved('unwanted.bin').existsSync(), isFalse);
      expect(native.activeTransfers, isEmpty);
    });

    test('declining while it is still arriving cancels the payload', () async {
      decline();
      await nearby.deliver(meta(7, 'slow.bin'));
      nearby.received!(peerId,
          Payload(id: 7, type: PayloadType.FILE, uri: payload('slow.bin')));
      expect((await result(7))['status'], 'failed');
      await waitFor(() => nearby.cancelled.contains(7) ? true : null);
      nearby.updates!(
          peerId,
          PayloadTransferUpdate(
              id: 7,
              bytesTransferred: 10,
              totalBytes: content.length,
              status: PayloadStatus.CANCELED));
      await waitFor(() => copier.discarded.isNotEmpty ? true : null);
      expect(native.activeTransfers, isEmpty);
    });

    test('a sender that is not this account or a friend is refused unasked',
        () async {
      final sent = await receive(7, 'stranger.bin', senderUid: 'stranger');

      expect(prompts, isEmpty);
      expect(sent['status'], 'failed');
      expect(saved('stranger.bin').existsSync(), isFalse);
      expect(native.activeTransfers, isEmpty);
    });

    test('from a friend asks, also when that friend is not auto-accepted',
        () async {
      Zap.put<TransferAdmissionService>(
          TransferAdmissionService(friendsService: _Friends(['ava'])));
      final sent = await receive(7, 'friend.bin', senderUid: 'ava');
      expect(prompts, [
        ['friend.bin']
      ]);
      expect(sent['status'], 'completed');
    });

    test('files that arrive together share a prompt, later ones ask again',
        () async {
      await nearby.deliver(meta(7, 'a.bin'));
      await nearby.deliver(meta(8, 'b.bin'));
      await nearby.deliverFile(7, payload('a.bin'), content.length);
      await nearby.deliverFile(8, payload('b.bin'), content.length);
      expect((await result(7))['status'], 'completed');
      expect((await result(8))['status'], 'completed');
      expect(prompts, [
        ['a.bin', 'b.bin']
      ]);

      await receive(9, 'c.bin');
      expect(prompts.last, ['c.bin']);
    });

    test('the prompt names the file as it will be saved', () async {
      await receive(7, 'photo.jpg', relativePath: 'trip/update.apk');
      expect(prompts, [
        ['photo.jpg']
      ]);
      expect(saved('trip/photo.jpg').existsSync(), isTrue);
      expect(saved('trip/update.apk').existsSync(), isFalse);
    });

    test('fewer bytes than announced are not saved', () async {
      final sent = await receive(7, 'short.bin', size: content.length + 1);
      expect(sent['status'], 'failed');
      expect(saved('short.bin').existsSync(), isFalse);
    });

    test('that never comes is given up on', () async {
      await nearby.deliver(meta(7, 'ghost.bin'));
      final sent = await result(7);
      expect(sent['status'], 'failed');
      expect(sent['detail'], contains('never sent'));
      await waitFor(() => native.activeTransfers.any(
              (t) => t.id == localId('tid-7') && t.status == 'Failed')
          ? true
          : null);
    });

    test('more bytes than announced are refused', () async {
      final sent = await receive(7, 'big.bin', size: 100);
      expect(sent['status'], 'failed');
      expect(saved('big.bin').existsSync(), isFalse);
    });
  });

  /// Payload [id] begins; [bytes] of it are here.
  void progress(int id, int bytes, {int total = 0}) {
    nearby.received!(peerId,
        Payload(id: id, type: PayloadType.FILE, uri: payload('part-$id')));
    nearby.updates!(
        peerId,
        PayloadTransferUpdate(
            id: id,
            bytesTransferred: bytes,
            totalBytes: total,
            status: PayloadStatus.IN_PROGRESS));
  }

  test('unannounced payloads share one storage budget', () {
    const mib = 1024 * 1024;
    progress(5, 100 * mib);
    expect(nearby.cancelled, isEmpty);
    progress(6, 100 * mib);
    expect(nearby.cancelled, [6]);
  });

  test('a file that is not accepted yet cannot arrive without limit', () async {
    NearbyNativeTransportServiceIncomingAccept.debugAcceptPrompt =
        (files, code) => Completer<TransferAcceptDecision?>().future;
    const gib = 1024 * 1024 * 1024;
    await nearby.deliver(meta(7, 'huge.bin', size: 8 * gib));
    progress(7, gib, total: 8 * gib);
    expect(nearby.cancelled, isEmpty);
    progress(7, 3 * gib, total: 8 * gib);
    expect((await result(7))['status'], 'failed');
    await waitFor(() => nearby.cancelled.contains(7) ? true : null);
    expect(native.activeTransfers, isEmpty);
  });

  test('an absurd size is refused unasked', () async {
    final answer = await offer([
      {...offered(7, 'a.bin'), 'size': 1 << 60}
    ]);
    expect(answer['accepted'], isEmpty);
    expect(prompts, isEmpty);
  });

  test('a payload that finished before its own event is still saved', () async {
    await nearby.deliver(meta(7, 'early.bin'));
    nearby.updates!(
        peerId,
        PayloadTransferUpdate(
            id: 7,
            bytesTransferred: content.length,
            totalBytes: content.length,
            status: PayloadStatus.SUCCESS));
    nearby.received!(peerId,
        Payload(id: 7, type: PayloadType.FILE, uri: payload('early.bin')));
    expect((await result(7))['status'], 'completed');
    expect(saved('early.bin').existsSync(), isTrue);
  });

  test('a payload nobody announces is cancelled and deleted', () async {
    nearby.received!(peerId,
        Payload(id: 5, type: PayloadType.FILE, uri: payload('orphan')));
    await waitFor(() => nearby.cancelled.contains(5) ? true : null);
    nearby.disconnect(peerId);
    await waitFor(() => copier.discarded.isNotEmpty ? true : null);
    expect(prompts, isEmpty);
  });

  group('an offer', () {
    test('asks once with the code, before any file arrives', () async {
      final answer = await offer([offered(7, 'a.bin'), offered(8, 'b.bin')]);
      expect(answer['accepted'], ['tid-7', 'tid-8']);
      expect(prompts, [
        ['a.bin', 'b.bin']
      ]);
      expect(codes, ['A1B2C']);

      expect((await receive(7, 'a.bin'))['status'], 'completed');
      expect((await receive(8, 'b.bin'))['status'], 'completed');
      expect(prompts, hasLength(1));
    });

    test('covers only the files it listed', () async {
      await offer([offered(7, 'a.bin')]);
      await receive(7, 'other.bin');
      expect(prompts, [
        ['a.bin'],
        ['other.bin']
      ]);
      // The approval was for the listed file and only for one use of it.
      await receive(9, 'late.bin');
      expect(prompts, hasLength(3));
    });

    test('whose last part never comes is declined', () async {
      await nearby.deliver({
        ...NearbyNativeProtocol.offerMessages(
            'offer-1', [offered(7, 'a.bin')],
            senderUid: 'me').single,
        'last': false,
      });
      final answer = await waitFor(() =>
          nearby.sentOfType(NearbyNativeProtocol.offerAnswer).firstOrNull);
      expect(answer['accepted'], isEmpty);
      expect(prompts, isEmpty);
    });

    test('that is declined takes nothing', () async {
      decline();
      final answer = await offer([offered(7, 'a.bin')]);
      expect(answer['accepted'], isEmpty);
    });

    test('from a stranger is declined unasked', () async {
      final answer =
          await offer([offered(7, 'a.bin')], senderUid: 'stranger');
      expect(answer['accepted'], isEmpty);
      expect(prompts, isEmpty);
    });

    test('approved files do not outlive the connection', () async {
      await offer([offered(7, 'a.bin')]);
      nearby.disconnect(peerId);
      connect();
      await receive(7, 'a.bin');
      expect(prompts, hasLength(2));
    });

    test('withdrawn after the yes no longer covers its files', () async {
      await offer([offered(7, 'a.bin')]);
      await nearby.deliver(NearbyNativeProtocol.offerCancelMessage('offer-1'));
      await receive(7, 'a.bin');
      expect(prompts, hasLength(2));
      // The second prompt is for a file without an offer: no code.
      expect(codes, ['A1B2C', null]);
    });

    test('withdrawn while the prompt is open approves nothing', () async {
      final answer = Completer<TransferAcceptDecision?>();
      NearbyNativeTransportServiceIncomingAccept.debugAcceptPrompt =
          (files, code) => answer.future;
      await nearby.deliver(NearbyNativeProtocol.offerMessages(
          'offer-1', [offered(7, 'a.bin')],
          senderUid: 'me').single);
      await nearby.deliver(NearbyNativeProtocol.offerCancelMessage('offer-1'));
      answer.complete(null);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(nearby.sentOfType(NearbyNativeProtocol.offerAnswer), isEmpty);
    });
  });

  test('the public name carries no account or device id', () {
    expect(nearby.advertisedName, endsWith('|Me'));
    final parts = nearby.advertisedName.split('|');
    expect(parts, hasLength(3));
    expect(parts[0], matches(RegExp(r'^[a-z0-9]{12}$')));
    expect(parts[1], parts[0]);
  });
}
