import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';

import 'peer_test_support.dart';
import 'transfer_workflow_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
      'cross-account peers exchange encrypted metadata and verified file bytes',
      () async {
    final receiver = TransferHarness();
    await receiver.init();
    final sender = PeerHarness(uid: 'sender');
    final sendingPeer = await sender.connect(targetUserId: 'me');
    sendingPeer.channel.open();
    sendingPeer.channel.respond = receiver.channel.onMessage;
    receiver.channel.respond = sendingPeer.channel.onMessage;
    addTearDown(() async {
      sender.dispose();
      await receiver.dispose();
    });
    final content = utf8.encode('Private transfer contents');
    final checksum = sha256.convert(content).toString();
    receiver.plan(size: content.length, checksum: checksum);
    final finalization = await sender.manager.sendData(
      name: 'file.txt',
      size: content.length,
      transferId: 'file',
      transferSessionId: 'session',
      sha256: checksum,
      createStream: (_) => Stream.value(content),
    );
    expect(finalization.isCompleted, isTrue);
    final textMessages = sendingPeer.channel.sent
        .where((m) => !m.isBinary)
        .map((m) => jsonDecode(m.text) as Map)
        .toList();
    expect(textMessages.map((m) => m['type']),
        containsAll(['crypto_init', 'metadata_encrypted', 'end']));
    expect(textMessages.map(jsonEncode).join(),
        isNot(contains('Private transfer contents')));
    expect(sendingPeer.channel.sent.firstWhere((m) => m.isBinary).binary,
        isNot(content));
    expect(
        receiver.history.rows
            .where((row) => !row.isSender.value)
            .single
            .status
            .value,
        'completed');
    expect(receiver.manager.debugEvents.map((e) => e.stage),
        contains('receive_finalize_saved'));
  });
}
