import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/app/theme/theme_settings_state.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/shared/widgets/sections/active_transfers_desktop_split.dart';
import 'package:zap/features/transfers/shared/widgets/transfer/transfer_progress_item.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/transfer_action_kind.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/state/zap.dart';

import '../../../../shared/get_storage_test_support.dart';

/// The transfer card face shows percent and time left; bytes, speed and file
/// count wait behind a tap.
void main() {
  tearDown(() async {
    await Zap.reset();
  });

  Future<void> initTheme(WidgetTester tester) async {
    final storage =
        await tester.runAsync(() => initTestStorage('progress_summary_test'));
    Zap.put<ThemeSettingsState>(ThemeSettingsState(storage: storage!));
  }

  ActiveTransfer sending({
    double progress = 0.45,
    Duration? eta = const Duration(minutes: 2, seconds: 5),
    TransferUiPhase phase = TransferUiPhase.transferring,
    String status = 'Sending…',
  }) =>
      ActiveTransfer(
        id: 'summary-row',
        fileName: 'holiday.mov',
        status: status,
        progress: progress,
        isDownload: false,
        phase: phase,
        currentSpeedBps: 2 * 1024 * 1024,
        transferredBytes: (progress * 200 * 1024 * 1024).round(),
        totalBytes: 200 * 1024 * 1024,
        batchIndex: 2,
        batchCount: 5,
        etaRemaining: eta,
      );

  Future<void> pumpCard(
    WidgetTester tester,
    ActiveTransfer transfer, {
    ThemeData? theme,
  }) async {
    await tester.pumpWidget(MaterialApp(
      theme: theme,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: TransferProgressItem(transfer: transfer),
        ),
      ),
    ));
    await tester.pump();
  }

  void expectDetailsHidden() {
    expect(find.text('File 2 of 5'), findsNothing);
    expect(find.textContaining('MB/s'), findsNothing);
    expect(find.textContaining(' / 200.0 MB'), findsNothing);
  }

  void expectDetailsShown() {
    expect(find.text('File 2 of 5'), findsOneWidget);
    expect(find.text('2.0 MB/s'), findsOneWidget);
    expect(find.text('90.0 MB / 200.0 MB'), findsOneWidget);
  }

  testWidgets('face shows only percent and time left', (tester) async {
    await initTheme(tester);
    await pumpCard(tester, sending());
    expect(find.text('45%'), findsOneWidget);
    expect(find.text('About 2 min 5 s left'), findsOneWidget);
    expectDetailsHidden();
  });

  testWidgets('tap opens the details, a second tap closes them',
      (tester) async {
    await initTheme(tester);
    final handle = tester.ensureSemantics();
    await pumpCard(tester, sending());

    final card = find.bySemanticsLabel(RegExp('holiday.mov')).first;
    expect(tester.getSemantics(card).hint, 'Show details');

    await tester.tap(find.text('holiday.mov'));
    await tester.pumpAndSettle();
    expectDetailsShown();
    expect(find.text('About 2 min 5 s left'), findsOneWidget);
    expect(tester.getSemantics(card).hint, 'Hide details');

    await tester.tap(find.text('holiday.mov'));
    await tester.pumpAndSettle();
    expectDetailsHidden();
    handle.dispose();
  });

  testWidgets('cancel button cancels without opening the details',
      (tester) async {
    await initTheme(tester);
    var cancelled = 0;
    await pumpCard(
      tester,
      sending().copyWith(
        actionLabel: 'Cancel',
        action: () => cancelled++,
        actionKind: TransferActionKind.cancel,
      ),
    );
    await tester.tap(find.byTooltip('Cancel'));
    await tester.pumpAndSettle();
    expect(cancelled, 1);
    expectDetailsHidden();
  });

  testWidgets('a new transfer in the same slot starts closed', (tester) async {
    await initTheme(tester);
    await pumpCard(tester, sending());
    await tester.tap(find.text('holiday.mov'));
    await tester.pumpAndSettle();
    expectDetailsShown();

    final next = ActiveTransfer(
      id: 'next-row',
      fileName: 'holiday.mov',
      status: 'Sending…',
      progress: 0.45,
      isDownload: false,
      phase: TransferUiPhase.transferring,
      currentSpeedBps: 2 * 1024 * 1024,
      transferredBytes: 90 * 1024 * 1024,
      totalBytes: 200 * 1024 * 1024,
      batchIndex: 2,
      batchCount: 5,
      etaRemaining: const Duration(seconds: 30),
    );
    await pumpCard(tester, next);
    expectDetailsHidden();
  });

  group('time left edge cases', () {
    testWidgets('below 3% the face says Calculating…', (tester) async {
      await initTheme(tester);
      await pumpCard(tester, sending(progress: 0.01));
      expect(find.text('Calculating…'), findsOneWidget);
      expect(find.textContaining('left'), findsNothing);
    });

    testWidgets('a zero or missing estimate says Calculating…, never 0 s',
        (tester) async {
      await initTheme(tester);
      await pumpCard(tester, sending(eta: Duration.zero));
      expect(find.text('Calculating…'), findsOneWidget);
      expect(find.textContaining('0 s'), findsNothing);

      await pumpCard(tester, sending(eta: null));
      expect(find.text('Calculating…'), findsOneWidget);
    });

    testWidgets('queued shows the Queued pill and no time left',
        (tester) async {
      await initTheme(tester);
      await pumpCard(
        tester,
        sending(
          progress: 0,
          eta: null,
          phase: TransferUiPhase.waiting,
          status: 'Queued',
        ),
      );
      expect(find.text('Queued'), findsOneWidget);
      expect(find.textContaining('left'), findsNothing);
      expect(find.text('Calculating…'), findsNothing);
    });

    testWidgets('done shows the Done pill, no time left and no tap target',
        (tester) async {
      await initTheme(tester);
      await pumpCard(
        tester,
        sending(progress: 1, eta: null, phase: TransferUiPhase.completed),
      );
      expect(find.text('Done'), findsOneWidget);
      expect(find.textContaining('left'), findsNothing);
      await tester.tap(find.text('holiday.mov'));
      await tester.pumpAndSettle();
      expectDetailsHidden();
    });

    testWidgets('failed shows the Failed pill and no time left',
        (tester) async {
      await initTheme(tester);
      await pumpCard(
        tester,
        sending(eta: null, phase: TransferUiPhase.failed),
      );
      expect(find.text('Failed'), findsOneWidget);
      expect(find.textContaining('left'), findsNothing);
    });
  });

  testWidgets('desktop detail pane shows the details without a tap',
      (tester) async {
    await initTheme(tester);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 800,
          child: ActiveTransfersDesktopSplit(transfers: [sending()]),
        ),
      ),
    ));
    await tester.pump();
    expectDetailsShown();
  });

  for (final (name, theme) in [
    ('light', AppTheme.lightTheme),
    ('dark', AppTheme.darkTheme),
  ]) {
    testWidgets('renders closed and open in the $name theme', (tester) async {
      await initTheme(tester);
      await pumpCard(tester, sending(), theme: theme);
      final context = tester.element(find.text('holiday.mov'));
      expect(AppTokens.isDark(context), name == 'dark');

      final title = tester.widget<Text>(find.text('holiday.mov'));
      expect(title.style?.color, AppTokens.textFor(context));
      final eta = tester.widget<Text>(find.text('About 2 min 5 s left'));
      expect(eta.style?.color, AppTokens.accentFor(context));

      await tester.tap(find.text('holiday.mov'));
      await tester.pumpAndSettle();
      expectDetailsShown();
      final speed = tester.widget<Text>(find.text('2.0 MB/s'));
      expect(speed.style?.color, AppTokens.mutedTextFor(context));
      expect(tester.takeException(), isNull);
    });
  }
}
