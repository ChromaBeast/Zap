import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/widgets/sections/active_transfers_aggregate.dart';
import 'package:zap/features/transfers/shared/widgets/sections/active_transfers_summary.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/state/zap.dart';

ActiveTransfer _row(
  String id, {
  double progress = 0.2,
  int? total,
  int? moved,
  TransferUiPhase phase = TransferUiPhase.transferring,
  VoidCallback? onCancel,
}) =>
    ActiveTransfer(
      id: id,
      fileName: '$id.bin',
      status: 'Sending…',
      progress: progress,
      isDownload: false,
      phase: phase,
      totalBytes: total,
      transferredBytes: moved,
      secondaryActionLabel: onCancel == null ? null : 'Cancel',
      secondaryAction: onCancel,
      secondaryActionKind: onCancel == null ? null : TransferActionKind.cancel,
    );

void main() {
  setUp(() async {
    await Zap.reset();
    Zap.testMode = true;
  });
  tearDown(Zap.reset);

  group('TransferAggregate', () {
    test('weights progress by size', () {
      const gb = 1024 * 1024 * 1024;
      final aggregate = TransferAggregate.of([
        _row('small', progress: 1, total: 1024, moved: 1024),
        _row('big', progress: 0, total: 4 * gb, moved: 0),
      ]);
      expect(aggregate.progress, lessThan(0.01));
      expect(aggregate.totalBytes, 4 * gb + 1024);
    });

    test('falls back to the average when a size is unknown', () {
      final aggregate = TransferAggregate.of([
        _row('a', progress: 1, total: 10),
        _row('b', progress: 0),
      ]);
      expect(aggregate.progress, 0.5);
      expect(aggregate.totalBytes, isNull);
    });
  });

  Future<void> pump(WidgetTester tester, List<ActiveTransfer> rows) async {
    await tester.pumpWidget(MaterialApp(
      navigatorKey: appRootNavigatorKey,
      home: Scaffold(body: ActiveTransfersSummary(transfers: rows)),
    ));
  }

  testWidgets('hidden for a single running transfer', (tester) async {
    await pump(tester, [
      _row('one'),
      _row('done', phase: TransferUiPhase.completed),
    ]);
    expect(find.text('Cancel all'), findsNothing);
    expect(find.textContaining('transfers in progress'), findsNothing);
  });

  testWidgets('Cancel all asks once, then cancels every running row',
      (tester) async {
    final cancelled = <String>[];
    var perRowPrompts = 0;
    VoidCallback cancel(String id) => () {
          // A transport's own action asks again unless Cancel all confirmed.
          if (!BulkTransferCancel.confirmed) {
            perRowPrompts++;
            return;
          }
          cancelled.add(id);
        };
    await pump(tester, [
      _row('a', total: 100, moved: 50, onCancel: cancel('a')),
      _row('b', total: 100, moved: 0, onCancel: cancel('b')),
      _row('c', phase: TransferUiPhase.failed, onCancel: cancel('c')),
    ]);
    expect(find.text('2 transfers in progress'), findsOneWidget);
    expect(find.text('50 B of 200 B'), findsOneWidget);

    await tester.tap(find.text('Cancel all'));
    await tester.pumpAndSettle();
    expect(find.text('Cancel all transfers?'), findsOneWidget);
    await tester.tap(find.text('Cancel all').last);
    await tester.pumpAndSettle();

    expect(cancelled, ['a', 'b']);
    expect(perRowPrompts, 0);
    expect(BulkTransferCancel.confirmed, isFalse);
  });

  testWidgets('keeping transfers going cancels nothing', (tester) async {
    final cancelled = <String>[];
    await pump(tester, [
      _row('a', onCancel: () => cancelled.add('a')),
      _row('b', onCancel: () => cancelled.add('b')),
    ]);
    await tester.tap(find.text('Cancel all'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep going'));
    await tester.pumpAndSettle();
    expect(cancelled, isEmpty);
  });
}
