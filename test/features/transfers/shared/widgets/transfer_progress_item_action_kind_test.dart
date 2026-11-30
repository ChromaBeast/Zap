import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/app/theme/theme_settings_state.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/shared/widgets/transfer/transfer_progress_item.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/state/zap.dart';

import '../../../../shared/get_storage_test_support.dart';

void main() {
  tearDown(() async {
    AppCopy.language = 'en';
    await Zap.reset();
  });

  Future<void> pumpItem(WidgetTester tester, ActiveTransfer transfer) async {
    final storage =
        await tester.runAsync(() => initTestStorage('action_kind_test'));
    Zap.put<ThemeSettingsState>(ThemeSettingsState(storage: storage!));
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: TransferProgressItem(transfer: transfer)),
    ));
    await tester.pump();
  }

  ActiveTransfer running({
    required String actionLabel,
    required VoidCallback action,
    TransferActionKind? actionKind,
  }) =>
      ActiveTransfer(
        id: 'hi-cancel',
        fileName: 'photo.jpg',
        status: 'Sending…',
        progress: 0.3,
        isDownload: false,
        phase: TransferUiPhase.transferring,
        actionLabel: actionLabel,
        action: action,
        actionKind: actionKind,
      );

  testWidgets('Hindi cancel label renders as the corner close', (tester) async {
    AppCopy.language = 'hi';
    final cancelLabel = AppCopy.text('ui35afca3b');
    expect(cancelLabel.toLowerCase().startsWith('cancel'), isFalse);
    var cancelled = 0;

    await pumpItem(
      tester,
      running(actionLabel: cancelLabel, action: () => cancelled++),
    );

    expect(find.byIcon(LucideIcons.x), findsOneWidget);
    expect(find.byTooltip(cancelLabel), findsOneWidget);
    expect(find.byType(AppButton), findsNothing);
    await tester.tap(find.byIcon(LucideIcons.x));
    expect(cancelled, 1);
  });

  testWidgets('explicit kind wins over the label text', (tester) async {
    await pumpItem(
      tester,
      running(
        actionLabel: 'Stop',
        action: () {},
        actionKind: TransferActionKind.cancel,
      ),
    );
    expect(find.byIcon(LucideIcons.x), findsOneWidget);
    expect(find.byType(AppButton), findsNothing);
  });

  testWidgets('a non-cancel action stays a footer button', (tester) async {
    await pumpItem(
      tester,
      running(actionLabel: AppCopy.text('ui8036af59'), action: () {}),
    );
    expect(find.byIcon(LucideIcons.x), findsNothing);
    expect(find.widgetWithText(AppButton, 'Retry'), findsOneWidget);
  });

  group('ActiveTransfer kinds and failure reasons', () {
    ActiveTransfer failed({String? detail, TransferFailureReason? reason}) =>
        ActiveTransfer(
          id: 'f',
          fileName: 'f.bin',
          status: 'Failed',
          progress: 0.1,
          isDownload: false,
          phase: TransferUiPhase.failed,
          detail: detail,
          failureReason: reason,
        );

    test('an explicit reason survives localized detail edits', () {
      AppCopy.language = 'hi';
      final row = failed(reason: TransferFailureReason.timeout)
          .copyWith(detail: AppCopy.text('uif93b3e8e'));
      expect(row.failureReason, TransferFailureReason.timeout);
    });

    test('an inferred reason follows the raw producer text', () {
      final row = failed();
      expect(row.failureReason, TransferFailureReason.other);
      expect(
        row.copyWith(detail: 'Permission denied').failureReason,
        TransferFailureReason.permission,
      );
      expect(
        row
            .copyWith(phase: TransferUiPhase.cancelled, status: 'Cancelled')
            .failureReason,
        isNull,
      );
    });

    test('action kinds clear with actions and re-infer for new labels', () {
      final row = ActiveTransfer(
        id: 'k',
        fileName: 'k.bin',
        status: 'Sending…',
        progress: 0.2,
        isDownload: false,
        actionLabel: 'Cancel',
        action: () {},
      );
      expect(row.actionKind, TransferActionKind.cancel);
      expect(row.copyWith(progress: 0.3).actionKind, TransferActionKind.cancel);
      expect(row.copyWith(clearActions: true).actionKind, isNull);
      expect(
        row.copyWith(actionLabel: 'Open').actionKind,
        TransferActionKind.other,
      );
    });
  });
}
