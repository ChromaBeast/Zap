import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/app/theme/theme_settings_state.dart';
import 'package:zap/features/transfers/shared/services/transfer/progress/transfer_progress_service.dart';
import 'package:zap/features/transfers/shared/widgets/transfer/dismissed_transfers.dart';
import 'package:zap/features/transfers/shared/widgets/transfer/transfer_progress_item.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/transfer_action_kind.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/state/zap.dart';

import '../../../../shared/get_storage_test_support.dart';

void main() {
  tearDown(() async {
    dismissedTransferIds.clear();
    await Zap.reset();
  });

  Future<void> pumpRow(WidgetTester tester, ActiveTransfer transfer) async {
    final storage =
        await tester.runAsync(() => initTestStorage('recovery_widget_test'));
    Zap.put<ThemeSettingsState>(ThemeSettingsState(storage: storage!));
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: TransferProgressItem(transfer: transfer)),
    ));
    await tester.pump();
  }

  ActiveTransfer failedRow({
    required bool isDownload,
    String? detail,
    TransferFailureReason? reason,
  }) =>
      ActiveTransfer(
        id: 'row-1',
        fileName: 'photo.jpg',
        status: 'Failed',
        progress: 0.4,
        isDownload: isDownload,
        phase: TransferUiPhase.failed,
        detail: detail,
        failureReason: reason,
      );

  testWidgets('a failed receive without actions still explains and recovers',
      (tester) async {
    await pumpRow(tester, failedRow(isDownload: true));

    expect(
        find.textContaining('Ask the sender to send it again'), findsOneWidget);
    expect(find.text('Setup checklist'), findsOneWidget);
    expect(find.text('Dismiss'), findsOneWidget);

    await tester.tap(find.text('Dismiss'));
    expect(dismissedTransferIds.contains('row-1'), isTrue);
  });

  testWidgets('a failed send without actions points to History',
      (tester) async {
    await pumpRow(tester, failedRow(isDownload: false));

    expect(find.textContaining('send it again from History'), findsOneWidget);
    expect(find.text('View history'), findsOneWidget);
    expect(find.text('Dismiss'), findsOneWidget);
  });

  testWidgets('a producer detail is kept and its actions win', (tester) async {
    final row = failedRow(isDownload: false, detail: 'Disk full').copyWith(
      actionLabel: 'Retry',
      action: () {},
      actionKind: TransferActionKind.retry,
      secondaryActionLabel: 'Dismiss',
      secondaryAction: () {},
    );
    await pumpRow(tester, row);

    expect(find.text('Disk full'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('View history'), findsNothing);
  });

  testWidgets('a cancelled row can be dismissed', (tester) async {
    await pumpRow(
      tester,
      failedRow(isDownload: true).copyWith(phase: TransferUiPhase.cancelled),
    );
    expect(find.text('Dismiss'), findsOneWidget);
    expect(find.text('Setup checklist'), findsNothing);
  });

  test('failed rows stay listed longer than finished rows', () {
    expect(
      TransferProgressService.terminalRetentionFor(TransferUiPhase.failed),
      greaterThan(TransferProgressService.terminalRetentionFor(
          TransferUiPhase.completed)),
    );
  });
}
