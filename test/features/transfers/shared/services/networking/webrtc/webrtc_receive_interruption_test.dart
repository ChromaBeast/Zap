import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';

import 'peer_test_support.dart';
import 'transfer_workflow_support.dart';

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

  test('a dropped connection mid-receive reports a failure and keeps the .part',
      () async {
    harness.plan(size: 6);
    final finalized = <WebRTCTransferFinalization>[];
    harness.manager.addTransferFinalizedListener(finalized.add);
    harness.metadata(size: 6);
    await harness.waitForMessage('accept');
    chunk([1, 2, 3]);
    await flushPeerCallbacks();

    await harness.manager.closeTransferSession(
        transferSessionId: 'session', reason: 'peer_connection_failed');
    for (var i = 0; i < 100 && finalized.isEmpty; i++) {
      await flushPeerCallbacks();
    }

    expect(finalized.single.isFailed, isTrue);
    expect(finalized.single.transferId, 'file');
    expect(harness.history.rows.single.status.value, 'failed');
    expect(harness.preferences.pendingPlan, isNull);
    final part = File('${harness.directory.path}/.zap-temp/file.part');
    expect(await part.readAsBytes(), [1, 2, 3]);
  });

  test('a sender waiting for acceptance fails as soon as the connection closes',
      () async {
    final clock = Stopwatch()..start();
    final send = harness.manager.sendData(
      name: 'file.txt',
      size: 3,
      transferId: 'file',
      transferSessionId: 'session',
      createStream: (offset) => Stream.value([1, 2, 3]),
    );
    final outcome = send.then<Object?>((value) => value, onError: (e) => e);
    await harness.waitForMessage('metadata');

    await harness.manager.closeTransferSession(
        transferSessionId: 'session', reason: 'peer_connection_failed');

    final result = await outcome.timeout(const Duration(seconds: 10));
    expect(result is WebRTCTransferFinalization ? result.isCompleted : false,
        isFalse);
    expect(clock.elapsed, lessThan(const Duration(seconds: 10)));
  });

  test('a key exchange still running when the connection closes is dropped',
      () async {
    harness.channel.receive({
      'type': 'crypto_init',
      'id': 'file',
      'publicKey': base64UrlEncode(List.filled(32, 9)),
    });
    // Lets the message start, but not finish.
    await Future<void>.microtask(() {});
    await Future<void>.microtask(() {});
    await harness.manager.closeTransferSession(
        transferSessionId: 'session', reason: 'peer_connection_failed');
    await Future<void>.delayed(const Duration(milliseconds: 500));

    expect(harness.controlMessages.map((message) => message['type']),
        isNot(contains('crypto_ready')));
    expect(harness.manager.debugEvents.map((event) => event.stage),
        isNot(contains('data_channel_message_malformed')));
  });
}
