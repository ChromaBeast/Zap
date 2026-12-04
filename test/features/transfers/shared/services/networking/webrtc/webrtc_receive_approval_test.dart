import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_incoming_approvals.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';

import 'peer_test_support.dart';
import 'transfer_workflow_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late TransferHarness harness;
  late List<IncomingTransferRequest> prompts;

  setUp(() async {
    harness = TransferHarness();
    await harness.init();
    prompts = [];
    harness.manager.addIncomingFileRequestHandler((request) {
      prompts.add(request);
      return true;
    });
  });
  tearDown(() => harness.dispose());

  bool accepted() =>
      harness.controlMessages.any((message) => message['type'] == 'accept');

  Future<void> waitForPrompt() async {
    for (var i = 0; i < 200 && prompts.isEmpty; i++) {
      await flushPeerCallbacks();
    }
    expect(prompts, isNotEmpty);
  }

  test('starting the connection does not approve what the peer sends back',
      () async {
    harness.metadata();
    await waitForPrompt();
    expect(accepted(), isFalse);
    expect(prompts.single.transferSessionId, 'session');
    expect(prompts.single.transferId, 'file');
  });

  test('an approval for one file does not let a different size through',
      () async {
    harness.manager.approveIncomingFiles(const [
      ApprovedIncomingFile(fileName: 'file.txt', size: 3, transferId: 'file'),
    ]);
    harness.metadata(size: 4);
    await waitForPrompt();
    expect(accepted(), isFalse);
  });

  test('a plan made for another file is not used for this one', () async {
    harness.preferences.setPendingPlan(PendingReceivePlan(
      destinationDirectory: harness.directory.path,
      duplicatePolicy: DuplicateNamePolicy.rename,
      files: const [ReceiveFilePlan(fileName: 'other.txt', size: 3)],
    ));
    harness.metadata();
    await waitForPrompt();
    expect(accepted(), isFalse);
  });

  test('Accept for a file that has since been replaced does nothing', () async {
    harness.metadata();
    await waitForPrompt();
    harness.manager.acceptIncomingTransfer(
        transferSessionId: 'session', transferId: 'old');
    await flushPeerCallbacks();
    expect(accepted(), isFalse);
    harness.manager.acceptIncomingTransfer(
        transferSessionId: 'session', transferId: 'file');
    expect((await harness.waitForMessage('accept'))['offset'], 0);
  });

  test('Reject for a file that has since been replaced does nothing', () async {
    harness.metadata();
    await waitForPrompt();
    harness.manager.rejectIncomingTransfer(
        transferSessionId: 'session', transferId: 'old');
    await flushPeerCallbacks();
    expect(harness.controlMessages.map((m) => m['type']),
        isNot(contains('reject')));
    harness.manager.rejectIncomingTransfer(
        transferSessionId: 'session', transferId: 'file');
    await harness.waitForMessage('reject');
  });
}
