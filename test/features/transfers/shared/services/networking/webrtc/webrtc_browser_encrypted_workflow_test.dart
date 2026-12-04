@TestOn('browser')
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_incoming_approvals.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/shared/state/zap.dart';

import 'peer_test_support.dart';

class _BrowserHistory extends Fake implements HistoryService {
  final rows = <TransferHistoryTableCompanion>[];
  @override
  void onInit() {}
  @override
  void onClose() {}
  @override
  Future<void> addEntry(TransferHistoryTableCompanion entry) async {
    rows.add(entry);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final validChecksum in [true, false]) {
    test(
        'browser encrypted transfer ${validChecksum ? 'downloads verified bytes' : 'rejects an invalid checksum'}',
        () async {
      await GetStorage.init();
      await GetStorage().erase();
      final receiver = PeerHarness();
      final history = _BrowserHistory();
      final preferences = ReceivePreferencesService();
      Zap.put<ReceivePreferencesService>(preferences);
      Zap.put<HistoryService>(history);
      final receivingChannel = (await receiver.connect()).channel..open();
      final sender = PeerHarness(uid: 'sender');
      final sendingChannel = (await sender.connect(targetUserId: 'me')).channel
        ..open();
      sendingChannel.respond = receivingChannel.onMessage;
      receivingChannel.respond = sendingChannel.onMessage;
      addTearDown(() async {
        sender.dispose();
        receiver.dispose();
        await GetStorage().erase();
      });

      final content = utf8.encode('Private browser transfer contents');
      final checksum = sha256.convert(validChecksum ? content : [0]).toString();
      preferences.setPendingPlan(PendingReceivePlan(
        destinationDirectory: 'Browser Downloads',
        duplicatePolicy: DuplicateNamePolicy.rename,
        files: [
          ReceiveFilePlan(
            fileName: 'browser.txt',
            size: content.length,
            transferId: 'file',
            sha256: checksum,
          ),
        ],
      ));
      // The plan stands for the user's Accept, which also approves the file.
      receiver.manager.approveIncomingFiles([
        ApprovedIncomingFile(
            fileName: 'browser.txt', size: content.length, transferId: 'file'),
      ]);
      final downloaded = <String>[];
      receiver.manager
          .addFileReceivedListener((_, path) => downloaded.add(path));
      final result = await sender.manager.sendData(
        name: 'browser.txt',
        size: content.length,
        transferId: 'file',
        transferSessionId: 'session',
        sha256: checksum,
        createStream: (_) => Stream.value(content),
      );
      await flushPeerCallbacks();

      expect(result.status, validChecksum ? 'completed' : 'failed');
      expect(downloaded, validChecksum ? ['Browser Downloads'] : isEmpty);
      expect(preferences.pendingPlan, isNull);
      expect(
          history.rows.where((row) => !row.isSender.value).single.status.value,
          validChecksum ? 'completed' : 'failed');
      final controls = sendingChannel.sent
          .where((message) => !message.isBinary)
          .map((message) => jsonDecode(message.text) as Map)
          .toList();
      expect(controls.map((message) => message['type']),
          containsAll(['crypto_init', 'metadata_encrypted', 'end']));
      expect(controls.map(jsonEncode).join(),
          isNot(contains('Private browser transfer contents')));
      expect(
          sendingChannel.sent.firstWhere((message) => message.isBinary).binary,
          isNot(content));
    });
  }
}
