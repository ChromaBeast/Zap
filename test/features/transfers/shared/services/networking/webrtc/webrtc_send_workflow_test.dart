import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';

import 'transfer_workflow_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late TransferHarness harness;
  setUp(() async {
    harness = TransferHarness();
    await harness.init();
  });
  tearDown(() => harness.dispose());

  void reply({int offset = 0, String status = 'completed'}) {
    harness.channel.respond = (message) {
      if (message.isBinary) return;
      final data = jsonDecode(message.text) as Map;
      if (data['type'] == 'metadata') {
        harness.channel.receive({'type': 'accept', 'offset': offset});
      } else if (data['type'] == 'end') {
        harness.channel.receive({
          'type': 'receive_finalized',
          'id': 'file',
          'status': status,
          'path': '/saved/file.txt'
        });
      }
    };
  }

  test('sends exact bytes and waits for recipient finalization before history',
      () async {
    reply();
    final progress = <double>[];
    harness.manager.addProgressListener((id, value) => progress.add(value));
    final result = await harness.manager.sendData(
        name: 'file.txt',
        size: 5,
        transferId: 'file',
        transferSessionId: 'session',
        relativePath: 'dir/file.txt',
        sourcePath: '/source/file.txt',
        sha256: 'checksum',
        createStream: (offset) => Stream.fromIterable([
              [1, 2],
              [3, 4, 5]
            ]));
    expect(result.isCompleted, isTrue);
    expect(
        harness.channel.sent.where((m) => m.isBinary).expand((m) => m.binary),
        [1, 2, 3, 4, 5]);
    expect(
        harness.controlMessages
            .firstWhere((m) => m['type'] == 'metadata')['relativePath'],
        'dir/file.txt');
    expect(progress.last, 1);
    expect(harness.history.rows.single.filePath.value, '/source/file.txt');
    expect(harness.history.rows.single.isSender.value, isTrue);
  });

  test('recipient offset is applied to source stream and resume listeners',
      () async {
    reply(offset: 2);
    final offsets = <int>[];
    harness.manager
        .addSenderResumeListener((id, offset, size) => offsets.add(offset));
    int? sourceOffset;
    await harness.manager.sendData(
        name: 'file.txt',
        size: 4,
        transferId: 'file',
        transferSessionId: 'session',
        createStream: (offset) {
          sourceOffset = offset;
          return Stream.value([3, 4]);
        });
    expect(sourceOffset, 2);
    expect(offsets, [2]);
    expect(harness.channel.sent.where((m) => m.isBinary).single.binary, [3, 4]);
  });

  for (final offset in [-1, 5]) {
    test('rejects resume offset $offset before opening the source', () async {
      reply(offset: offset);
      var opened = false;
      await expectLater(
          harness.manager.sendData(
              name: 'file.txt',
              size: 4,
              transferId: 'file',
              transferSessionId: 'session',
              createStream: (_) {
                opened = true;
                return const Stream.empty();
              }),
          throwsStateError);
      expect(opened, isFalse);
    });
  }

  for (final bytes in [
    [1, 2],
    [1, 2, 3, 4]
  ]) {
    test('source length ${bytes.length} cannot finalize declared size 3',
        () async {
      reply();
      await expectLater(
          harness.manager.sendData(
              name: 'file.txt',
              size: 3,
              transferId: 'file',
              transferSessionId: 'session',
              createStream: (_) => Stream.value(bytes)),
          throwsStateError);
      expect(harness.controlMessages.where((m) => m['type'] == 'end'), isEmpty);
      expect(harness.history.rows, isEmpty);
    });
  }

  for (final status in ['failed', 'cancelled', 'skipped']) {
    test('recipient $status result controls sender history status', () async {
      reply(status: status);
      final result = await harness.manager.sendData(
          name: 'file.txt',
          size: 0,
          transferId: 'file',
          transferSessionId: 'session',
          createStream: (_) => const Stream.empty());
      expect(result.status, status);
      // Skipped is recorded as skipped (a success, labelled "Skipped").
      expect(harness.history.rows.single.status.value, status);
    });
  }

  test('rejection never reads source stream or sends bytes', () async {
    harness.channel.respond = (message) {
      if (!message.isBinary && jsonDecode(message.text)['type'] == 'metadata') {
        harness.channel.receive({'type': 'reject'});
      }
    };
    var read = false;
    await expectLater(
        harness.manager.sendData(
            name: 'file.txt',
            size: 3,
            transferId: 'file',
            transferSessionId: 'session',
            createStream: (_) {
              read = true;
              return Stream.value([1, 2, 3]);
            }),
        throwsException);
    expect(read, isFalse);
    expect(harness.channel.sent.where((m) => m.isBinary), isEmpty);
  });

  test('closed channel prevents sending and records a useful diagnostic',
      () async {
    await harness.channel.close();
    await expectLater(
        harness.manager.sendData(
            name: 'file.txt',
            size: 3,
            transferId: 'file',
            transferSessionId: 'session',
            createStream: (_) => Stream.value([1, 2, 3])),
        throwsException);
    expect(harness.manager.debugEvents.map((e) => e.stage),
        contains('send_blocked_data_channel_closed'));
  });

  test('large stream is split into bounded ordered chunks without byte loss',
      () async {
    reply();
    final bytes = List.generate(700000, (i) => i % 251);
    await harness.manager.sendData(
        name: 'file.txt',
        size: bytes.length,
        transferId: 'file',
        transferSessionId: 'session',
        createStream: (_) => Stream.value(bytes));
    final chunks = harness.channel.sent.where((m) => m.isBinary).toList();
    expect(chunks.length, greaterThan(1));
    expect(chunks.expand((m) => m.binary), bytes);
  });
}
