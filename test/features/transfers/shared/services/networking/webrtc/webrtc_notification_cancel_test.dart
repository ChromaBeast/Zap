import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/transfer/cancel/transfer_cancel_router.dart';

import '../../notification/notification_cancel_test_support.dart';
import 'transfer_workflow_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late TransferCancelRouter router;
  late TransferHarness harness;

  setUp(() async {
    router = TransferCancelRouter();
    harness = TransferHarness(cancelRouter: router);
    await harness.init();
  });
  tearDown(() => harness.dispose());

  test('notification Cancel stops a WebRTC receive and ends it cancelled',
      () async {
    final notifications = await notificationServiceWith(router);
    final finalized = <WebRTCTransferFinalization>[];
    harness.manager.addTransferFinalizedListener(finalized.add);
    harness.plan();
    harness.metadata();
    await harness.waitForMessage('accept');
    harness.channel
        .onMessage!(RTCDataChannelMessage.fromBinary(Uint8List.fromList([1])));

    await tapNotificationCancel(notifications, 'file', isDownload: true);

    final cancel = await harness.waitForMessage('cancel');
    expect(cancel['id'], 'file');
    expect(cancel['actor'], 'receiver');
    expect(finalized.single.isCancelled, isTrue);
    expect(harness.history.rows.single.status.value, 'cancelled');
    expect(await File('${harness.directory.path}/.zap-temp/file.part').exists(),
        isFalse);
    expect(await File('${harness.directory.path}/file.txt').exists(), isFalse);
  });
}
