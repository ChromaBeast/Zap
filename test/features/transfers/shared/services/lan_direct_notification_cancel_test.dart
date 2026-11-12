import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/cancel/transfer_cancel_router.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';

import 'lan_loopback_harness.dart';
import 'notification/notification_cancel_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late TransferCancelRouter router;
  LanLoopback? lan;

  setUp(() => router = TransferCancelRouter());
  tearDown(() async => lan?.dispose());

  Future<ActiveTransfer> reaches(
    LanDirectTransportService side,
    bool Function(ActiveTransfer) test,
  ) async {
    for (var i = 0; i < 500; i++) {
      final match = side.activeTransfers.where(test).firstOrNull;
      if (match != null) return match;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    throw TimeoutException('No matching LAN transfer');
  }

  test('notification Cancel stops a LAN send and the card ends cancelled',
      () async {
    lan = await LanLoopback.start(senderCancelRouter: router);
    final notifications = await notificationServiceWith(router);
    // Hold the receiver's decision so the sender is mid-transfer, waiting.
    lan!.storage.hold = Completer<void>();
    final source = File('${lan!.directory.path}/outbox/big.bin');
    await source.create(recursive: true);
    await source.writeAsBytes(Uint8List(4 * 1024 * 1024));
    final send = lan!.sender.sendFilesToDevice(lan!.target, [
      ShareableFile(name: 'big.bin', size: 4 * 1024 * 1024, path: source.path)
    ]);
    final failure =
        expectLater(send, throwsA(isA<LanDirectTransferStartedException>()));

    final card = await reaches(lan!.sender, (t) => !t.phase.isTerminal);
    await tapNotificationCancel(notifications, card.id);
    await failure;
    lan!.storage.hold!.complete();

    final ended = lan!.sender.activeTransfers.single;
    expect(ended.id, card.id);
    expect(ended.phase, TransferUiPhase.cancelled);
    expect(File('${lan!.inbox}/big.bin').existsSync(), isFalse);
    // Already ended: a second tap finds no owner and changes nothing.
    expect(await router.cancel(card.id), isFalse);
  });

  test('notification Cancel stops a LAN receive and the card ends cancelled',
      () async {
    lan = await LanLoopback.start(receiverCancelRouter: router);
    final notifications = await notificationServiceWith(router);
    final peer = await lan!.connectRaw();
    final decision = await peer.offer('movie.bin', List<int>.filled(1024, 7));
    expect(decision['action'], 'receive');
    peer.socket.add(List<int>.filled(100, 7)); // stall partway through

    final card = await lan!.receiverReaches(TransferUiPhase.transferring);
    await tapNotificationCancel(notifications, card.id, isDownload: true);

    await reaches(lan!.receiver,
        (t) => t.id == card.id && t.phase == TransferUiPhase.cancelled);
    // The socket error the cancel causes must not turn it into a failure.
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(
        lan!.receiver.activeTransfers.single.phase, TransferUiPhase.cancelled);
    expect(File('${lan!.inbox}/movie.bin').existsSync(), isFalse);
    expect(lan!.tempLeftovers(), isEmpty);
    peer.socket.destroy();
  });
}
