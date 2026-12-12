import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/notification/models/transfer_notification_stage.dart';

void main() {
  TransferNotificationStage infer(
    String body, {
    bool ongoing = false,
    bool indeterminate = false,
    bool completeIcon = false,
    double? progress,
  }) {
    return inferTransferNotificationStage(
      body: body,
      ongoing: ongoing,
      indeterminate: indeterminate,
      showCompleteIcon: completeIcon,
      progress: progress,
    );
  }

  test('explicit completion icon wins over wording', () {
    expect(infer('failed', completeIcon: true),
        TransferNotificationStage.completed);
  });

  test('recognizes request and failure wording', () {
    expect(
        infer('Action needed: review file'), TransferNotificationStage.request);
    expect(infer('Incoming file request'), TransferNotificationStage.request);
    expect(infer('Could not save the file'), TransferNotificationStage.failed);
    expect(infer('An error occurred'), TransferNotificationStage.failed);
  });

  test('recognizes terminal and finishing wording', () {
    expect(infer('Transfer cancelled'), TransferNotificationStage.cancelled);
    expect(infer('Skipped by recipient'), TransferNotificationStage.skipped);
    expect(infer('Saving on recipient device'),
        TransferNotificationStage.finalizing);
    expect(infer('Resuming transfer'), TransferNotificationStage.resuming);
    expect(infer('Saved on this device'), TransferNotificationStage.completed);
  });

  test('recognizes waiting, connection, and preparation wording', () {
    expect(infer('Waiting for approval'), TransferNotificationStage.waiting);
    expect(infer('Connecting to device'), TransferNotificationStage.connecting);
    expect(infer('Preparing transfer'), TransferNotificationStage.preparing);
    expect(infer('Integrity request received'),
        TransferNotificationStage.preparing);
  });

  test('falls back to progress, ongoing, or neutral state', () {
    expect(infer('Moving bytes', progress: 0.2),
        TransferNotificationStage.transferring);
    expect(
        infer('No detail', ongoing: true), TransferNotificationStage.preparing);
    expect(infer('No detail', indeterminate: true),
        TransferNotificationStage.preparing);
    expect(infer(''), TransferNotificationStage.neutral);
  });
}
