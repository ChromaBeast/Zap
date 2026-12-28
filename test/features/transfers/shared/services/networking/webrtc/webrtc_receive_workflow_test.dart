import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';

import 'transfer_workflow_support.dart';
import 'peer_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late TransferHarness harness;
  setUp(() async {
    harness = TransferHarness();
    await harness.init();
  });
  tearDown(() => harness.dispose());

  void chunk(List<int> bytes) => harness.channel
      .onMessage!(RTCDataChannelMessage.fromBinary(Uint8List.fromList(bytes)));

  Future<Map<String, dynamic>> finish(List<int> bytes) async {
    chunk(bytes);
    harness.channel.receive({'type': 'end', 'id': 'file'});
    return harness.waitForMessage('receive_finalized');
  }

  test('receives verified bytes, creates directories and records completion',
      () async {
    final checksum = sha256.convert([1, 2, 3]).toString();
    harness.plan(relativePath: 'folder/file.txt', checksum: checksum);
    final progress = <double>[];
    harness.manager.addProgressListener((id, value) => progress.add(value));
    final finalized = <WebRTCTransferFinalization>[];
    harness.manager.addTransferFinalizedListener(finalized.add);
    harness.metadata(checksum: checksum);
    expect((await harness.waitForMessage('accept'))['offset'], 0);
    final message = await finish([1, 2, 3]);
    expect(message['status'], 'completed');
    final saved = File('${harness.directory.path}/folder/file.txt');
    expect(await saved.readAsBytes(), [1, 2, 3]);
    expect(harness.preferences.pendingPlan, isNull);
    expect(progress.last, 1);
    expect(harness.history.rows.single.status.value, 'completed');
    expect(finalized.single.isCompleted, isTrue);
  });

  test('the file keeps its approved name whatever the relative path ends in',
      () async {
    harness.plan(relativePath: 'folder/setup.exe');
    harness.metadata();
    await harness.waitForMessage('accept');
    expect((await finish([1, 2, 3]))['status'], 'completed');
    expect(
        await File('${harness.directory.path}/folder/file.txt').readAsBytes(),
        [1, 2, 3]);
    expect(File('${harness.directory.path}/folder/setup.exe').existsSync(),
        isFalse);
  });

  test('another file announced mid-receive is refused, not saved in its place',
      () async {
    harness.plan();
    harness.metadata();
    await harness.waitForMessage('accept');
    chunk([1]);
    harness.channel.receive({
      'type': 'metadata',
      'id': 'other',
      'name': 'run.bat',
      'relativePath': 'run.bat',
      'size': 3,
    });
    await harness.waitForMessage('reject');
    expect((await finish([2, 3]))['status'], 'completed');
    expect(await File('${harness.directory.path}/file.txt').readAsBytes(),
        [1, 2, 3]);
    expect(File('${harness.directory.path}/run.bat').existsSync(), isFalse);
  });

  test('a peer can only cancel its own transfer', () async {
    final finalized = <WebRTCTransferFinalization>[];
    harness.manager.addTransferFinalizedListener(finalized.add);
    harness.plan();
    harness.metadata();
    await harness.waitForMessage('accept');
    harness.channel.receive({'type': 'cancel', 'id': 'someone-elses-file'});
    for (var i = 0; i < 100 && finalized.isEmpty; i++) {
      await flushPeerCallbacks();
    }
    expect(finalized.single.transferId, 'file');
    expect(finalized.single.isCancelled, isTrue);
  });

  test('a peer cannot confirm a file that was not sent to it', () async {
    harness.channel.receive({
      'type': 'receive_finalized',
      'id': 'someone-elses-file',
      'status': 'completed',
    });
    await flushPeerCallbacks();
    expect(harness.manager.debugEvents.map((e) => e.stage),
        contains('receive_finalized_ignored_foreign'));
  });

  test('an ICE restart during receive preserves bytes and checksum state',
      () async {
    await harness.manager.init('local-device');
    harness.peerHarness.db.ref('transfer_sessions/me/session').set({
      'recipientUid': 'me',
      'recipientDeviceId': 'local-device',
      'senderDeviceId': 'remote-device',
      'authorizationMode': 'self',
      'expiresAt':
          DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch,
    });
    final checksum = sha256.convert([1, 2, 3]).toString();
    harness.plan(checksum: checksum);
    harness.metadata(checksum: checksum);
    await harness.waitForMessage('accept');
    chunk([1]);
    await flushPeerCallbacks();
    harness.peerHarness.db.signalingRef('me', 'local-device').emitChild({
      'type': 'offer',
      'senderId': 'me',
      'senderDeviceId': 'remote-device',
      'transferId': 'session',
      'ts': DateTime.now().millisecondsSinceEpoch,
      'sdp': 'ice-restart-offer',
      'sdpType': 'offer',
    });
    for (var i = 0;
        i < 200 &&
            !harness.manager.debugEvents.any((e) => e.stage == 'answer_sent');
        i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(harness.manager.debugEvents.map((e) => e.stage),
        contains('answer_sent'));
    expect(harness.peerHarness.peers, hasLength(1));
    expect((await finish([2, 3]))['status'], 'completed');
    expect(await File('${harness.directory.path}/file.txt').readAsBytes(),
        [1, 2, 3]);
  });

  test('checksum mismatch preserves existing destination and reports failure',
      () async {
    final destination = File('${harness.directory.path}/file.txt');
    await destination.writeAsString('original');
    harness.plan(policy: DuplicateNamePolicy.replace, checksum: '0' * 64);
    harness.metadata();
    await harness.waitForMessage('accept');
    expect((await finish([1, 2, 3]))['status'], 'failed');
    expect(await destination.readAsString(), 'original');
    expect(harness.history.rows.single.status.value, 'failed');
  });

  for (final policy in DuplicateNamePolicy.values) {
    test('duplicate policy ${policy.name} preserves the selected behavior',
        () async {
      final destination = File('${harness.directory.path}/file.txt');
      await destination.writeAsString('original');
      harness.plan(policy: policy);
      harness.metadata();
      await harness.waitForMessage('accept');
      final message = await finish([1, 2, 3]);
      expect(message['status'],
          policy == DuplicateNamePolicy.skip ? 'skipped' : 'completed');
      if (policy == DuplicateNamePolicy.replace) {
        expect(await destination.readAsBytes(), [1, 2, 3]);
      } else {
        expect(await destination.readAsString(), 'original');
      }
      if (policy == DuplicateNamePolicy.rename) {
        expect(
            await File('${harness.directory.path}/file (1).txt').readAsBytes(),
            [1, 2, 3]);
      }
    });
  }

  test('resumes a partial download and hashes the complete saved file',
      () async {
    harness.plan(checksum: sha256.convert([1, 2, 3]).toString());
    final partial = File('${harness.directory.path}/.zap-temp/file.part');
    await partial.parent.create(recursive: true);
    await partial.writeAsBytes([1]);
    final offsets = <int>[];
    harness.manager
        .addResumeListener((id, offset, size) => offsets.add(offset));
    harness.metadata();
    expect((await harness.waitForMessage('accept'))['offset'], 1);
    expect(offsets, [1]);
    expect((await finish([2, 3]))['status'], 'completed');
    expect(await File('${harness.directory.path}/file.txt').readAsBytes(),
        [1, 2, 3]);
  });

  test('an unopenable temp file rejects instead of leaving the sender waiting',
      () async {
    harness.plan();
    // A directory squatting on the partial's path makes the open throw.
    await Directory('${harness.directory.path}/.zap-temp/file.part')
        .create(recursive: true);
    harness.metadata();
    await harness.waitForMessage('reject');
    expect(harness.controlMessages.map((m) => m['type']),
        isNot(contains('accept')));
  });

  test('pre-metadata chunks are buffered then written in arrival order',
      () async {
    harness.plan();
    chunk([1, 2]);
    harness.metadata();
    await harness.waitForMessage('accept');
    expect((await finish([3]))['status'], 'completed');
    expect(await File('${harness.directory.path}/file.txt').readAsBytes(),
        [1, 2, 3]);
    expect(harness.manager.debugEvents.map((e) => e.stage),
        contains('receive_buffered_chunks_flushed'));
  });

  test('legacy whole-file gzip is refused before any byte is kept', () async {
    // It inflates with no size cap before the checksum runs, and no current
    // sender uses it.
    final payload = gzip.encode([1, 2, 3]);
    harness.plan(
        size: payload.length, checksum: sha256.convert([1, 2, 3]).toString());
    harness.metadata(size: payload.length, compressed: true);
    await harness.waitForMessage('reject');
    expect(harness.manager.debugEvents.map((e) => e.stage),
        contains('receive_rejected_legacy_compression'));
    expect(File('${harness.directory.path}/file.txt').existsSync(), isFalse);
  });

  test('cancellation removes partial bytes and ignores later frames', () async {
    harness.plan();
    harness.metadata();
    await harness.waitForMessage('accept');
    chunk([1]);
    final staleCallback = harness.channel.onMessage!;
    await harness.manager.cancelActiveTransfer(
        transferId: 'file',
        transferSessionId: 'session',
        actor: 'receiver',
        reason: 'user_cancelled');
    expect(await File('${harness.directory.path}/.zap-temp/file.part').exists(),
        isFalse);
    staleCallback(RTCDataChannelMessage.fromBinary(Uint8List.fromList([2, 3])));
    staleCallback(RTCDataChannelMessage(jsonEncode(
        {'type': 'metadata', 'id': 'file', 'name': 'file.txt', 'size': 3})));
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(await File('${harness.directory.path}/file.txt').exists(), isFalse);
    expect(
        harness.controlMessages
            .where((m) => m['type'] == 'cancel')
            .single['actor'],
        'receiver');
  });

  test('malformed messages are isolated from subsequent valid transfers',
      () async {
    harness.channel.onMessage!(RTCDataChannelMessage('[]'));
    harness.channel.onMessage!(RTCDataChannelMessage('invalid json'));
    harness.plan(size: 0);
    harness.metadata(size: 0);
    await harness.waitForMessage('accept');
    harness.channel.receive({'type': 'end', 'id': 'file'});
    expect((await harness.waitForMessage('receive_finalized'))['status'],
        'completed');
    expect(await File('${harness.directory.path}/file.txt').length(), 0);
    expect(
        harness.manager.debugEvents
            .where((e) => e.stage == 'data_channel_message_malformed'),
        hasLength(2));
  });

  test('plaintext metadata from another account is rejected', () async {
    final crossAccount = TransferHarness();
    await crossAccount.init(targetUserId: 'someone-else');
    addTearDown(crossAccount.dispose);
    crossAccount.plan();
    crossAccount.metadata();
    expect(await crossAccount.waitForMessage('reject'), isNotNull);
    expect(crossAccount.controlMessages.where((m) => m['type'] == 'accept'),
        isEmpty);
    expect(
        crossAccount.manager.debugEvents
            .where((e) => e.stage == 'receive_rejected_unencrypted'),
        hasLength(1));
  });
}
