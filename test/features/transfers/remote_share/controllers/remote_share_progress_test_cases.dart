part of 'remote_share_request_lifecycle_test.dart';

void _registerProgressCases(
  RemoteShareWorkflow Function() workflow,
  _RecordingDatabase Function() database,
  Future<void> Function(WidgetTester) finish,
) {
  for (final isDownload in [false, true]) {
    testWidgets(
        'cloud snapshots preserve local ${isDownload ? 'receive' : 'send'} progress',
        (tester) async {
      final controller = workflow();
      await controller.initiateUserTransfer(
          ShareableFile(name: 'large.apk', size: 1000), 'friend-1',
          transferId: 'apk');
      // Install an active endpoint fixture after the public workflow creates
      // its runtime subscription. Network byte callbacks own these values.
      controller.activeRemoteTransfers[0] =
          controller.activeRemoteTransfers.single.copyWith(
        isDownload: isDownload,
        progress: 0.6,
        transferredBytes: 600,
        totalBytes: 1000,
        phase: TransferUiPhase.transferring,
        status: 'Transferring…',
      );
      final ref = database().refs['transfers/sender-1/apk']!;
      for (final progress in [0.4, 0.8, 1.0]) {
        ref.emit({
          'fileSize': 1000,
          'progress': progress,
          'bytesTransferred': (progress * 1000).round(),
          'totalBytes': 1000,
          'status': 'transferring',
          'stage': progress == 1.0 ? 'finalizing' : 'transferring'
        });
        await tester.pump();
        final row = controller.activeRemoteTransfers.single;
        expect(row.progress, 0.6);
        expect(row.transferredBytes, 600);
        expect(row.phase, TransferUiPhase.transferring);
      }
      ref.emit({
        'status': 'failed',
        'stage': 'failed',
        'failureReason': 'Connection closed'
      });
      await tester.pump();
      expect(controller.activeRemoteTransfers.single.phase,
          TransferUiPhase.failed);
      expect(
          controller.activeRemoteTransfers.single.detail, 'Connection closed');
      await tester.pump(TransferProgressService.defaultTerminalRetention);
      await finish(tester);
    });
  }
}
