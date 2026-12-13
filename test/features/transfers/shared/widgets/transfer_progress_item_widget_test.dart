import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/app/theme/theme_settings_state.dart';
import 'package:zap/core/widgets/app_progress_bar.dart';
import 'package:zap/features/transfers/shared/widgets/sections/active_transfers_desktop_split.dart';
import 'package:zap/features/transfers/shared/widgets/transfer/transfer_progress_item.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/state/zap.dart';

import '../../../../shared/get_storage_test_support.dart';

void main() {
  tearDown(() async {
    await Zap.reset();
  });

  Future<void> initTheme(WidgetTester tester) async {
    final storage =
        await tester.runAsync(() => initTestStorage('progress_widget_test'));
    Zap.put<ThemeSettingsState>(ThemeSettingsState(storage: storage!));
  }

  testWidgets(
      'TransferProgressItem shows percent and time left; tap reveals speed and bytes',
      (tester) async {
    await initTheme(tester);

    final transfer = ActiveTransfer(
      id: 'active-speed-transfer',
      fileName: 'dataset.zip',
      status: 'Sending…',
      progress: 0.45,
      isDownload: false,
      phase: TransferUiPhase.transferring,
      currentSpeedBps: 12 * 1024 * 1024 + 400 * 1024, // ~12.4 MB/s
      transferredBytes: 45 * 1024 * 1024,
      totalBytes: 100 * 1024 * 1024,
      etaRemaining: const Duration(seconds: 5),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: TransferProgressItem(transfer: transfer),
          ),
        ),
      ),
    );
    await tester.pump();

    // Verify file name and percentage
    expect(find.text('dataset.zip'), findsOneWidget);
    expect(find.text('45%'), findsOneWidget);

    // The card face carries only percent and time left.
    expect(find.text('About 5 s left'), findsOneWidget);
    expect(find.textContaining('MB/s'), findsNothing);
    expect(find.textContaining('45.0 MB / 100.0 MB'), findsNothing);

    await tester.tap(find.text('dataset.zip'));
    await tester.pumpAndSettle();
    expect(find.textContaining('MB/s'), findsOneWidget);
    expect(find.textContaining('45.0 MB / 100.0 MB'), findsOneWidget);

    // Verify progress bar is rendered
    expect(find.byType(AppProgressBar), findsOneWidget);
  });

  testWidgets('TransferProgressItem displays completed state with final size',
      (tester) async {
    await initTheme(tester);

    final transfer = ActiveTransfer(
      id: 'completed-transfer',
      fileName: 'photo.jpg',
      status: 'Completed',
      progress: 1.0,
      isDownload: true,
      phase: TransferUiPhase.completed,
      totalBytes: 4 * 1024 * 1024,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TransferProgressItem(transfer: transfer),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('photo.jpg'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
    expect(find.textContaining('Received'), findsOneWidget);
    expect(find.textContaining('4.0 MB'), findsOneWidget);
  });

  testWidgets('TransferProgressItem displays failure state and detail',
      (tester) async {
    await initTheme(tester);

    final transfer = ActiveTransfer(
      id: 'failed-transfer',
      fileName: 'backup.tar',
      status: 'Failed',
      progress: 0.3,
      isDownload: false,
      phase: TransferUiPhase.failed,
      detail: 'Network disconnected',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TransferProgressItem(transfer: transfer),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('backup.tar'), findsOneWidget);
    expect(find.text('Failed'), findsOneWidget);
    expect(find.text('Network disconnected'), findsOneWidget);
  });

  testWidgets(
      'TransferProgressItem shows the target without the route label when transferring',
      (tester) async {
    await initTheme(tester);

    final transfer = ActiveTransfer(
      id: 'route-test',
      fileName: 'doc.pdf',
      status: 'Sending…',
      progress: 0.1,
      isDownload: false,
      phase: TransferUiPhase.transferring,
      targetLabel: 'Laptop',
      routeLabel: 'LAN Direct',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TransferProgressItem(transfer: transfer),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('To Laptop'), findsOneWidget);
    expect(find.textContaining('LAN Direct'), findsNothing);
  });

  testWidgets(
      'TransferProgressItem displays Waiting badge and Waiting for sender subtitle when receiver is waiting',
      (tester) async {
    await initTheme(tester);

    final transfer = ActiveTransfer(
      id: 'waiting-test',
      fileName: 'large_archive.zip',
      status: 'Waiting for sender…',
      progress: 0.0,
      isDownload: true,
      phase: TransferUiPhase.waiting,
      targetLabel: 'Alice',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TransferProgressItem(transfer: transfer),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Waiting'), findsOneWidget);
    expect(find.textContaining('Waiting for Alice to send'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('100 percent stays Verifying until the transfer completes',
      (tester) async {
    await initTheme(tester);
    final transfer = ActiveTransfer(
      id: 'verifying-test',
      fileName: 'archive.zip',
      status: 'Verifying integrity…',
      progress: 1,
      isDownload: true,
      phase: TransferUiPhase.verifying,
    );

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: TransferProgressItem(transfer: transfer)),
    ));

    expect(find.text('Verifying'), findsOneWidget);
    expect(find.text('Done'), findsNothing);
    expect(find.text('100%'), findsOneWidget);
  });

  testWidgets('ETA, batch position and metrics fit a narrow card',
      (tester) async {
    await initTheme(tester);
    final transfer = ActiveTransfer(
      id: 'narrow-test',
      fileName: 'very-long-backup-file-name.zip',
      status: 'Sending…',
      progress: 0.45,
      isDownload: false,
      phase: TransferUiPhase.transferring,
      targetLabel: 'Living room laptop',
      batchIndex: 3,
      batchCount: 8,
      transferredBytes: 450 * 1024 * 1024,
      totalBytes: 1000 * 1024 * 1024,
      etaRemaining: const Duration(minutes: 3),
    );

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 300,
            child: TransferProgressItem(transfer: transfer),
          ),
        ),
      ),
    ));

    expect(find.textContaining('3 min left'), findsOneWidget);
    expect(find.text('File 3 of 8'), findsNothing);
    await tester.tap(find.text('very-long-backup-file-name.zip'));
    await tester.pumpAndSettle();
    expect(find.text('File 3 of 8'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop transfer list opens the selected transfer details',
      (tester) async {
    await initTheme(tester);
    final first = ActiveTransfer(
      id: 'desktop-first',
      fileName: 'first.zip',
      status: 'Sending…',
      progress: 0.4,
      isDownload: false,
      phase: TransferUiPhase.transferring,
      targetLabel: 'Alice',
    );
    final second = ActiveTransfer(
      id: 'desktop-second',
      fileName: 'second.zip',
      status: 'Sending…',
      progress: 0.6,
      isDownload: false,
      phase: TransferUiPhase.transferring,
      targetLabel: 'Bob',
    );

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 700,
          child: ActiveTransfersDesktopSplit(transfers: [first, second]),
        ),
      ),
    ));

    expect(find.textContaining('To Alice'), findsOneWidget);
    await tester.tap(find.text('second.zip'));
    await tester.pump();
    expect(find.textContaining('To Bob'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  ActiveTransfer running({double progress = 0.01, Duration? eta}) =>
      ActiveTransfer(
        id: 'eta-row',
        fileName: 'big.iso',
        status: 'Sending…',
        progress: progress,
        isDownload: false,
        phase: TransferUiPhase.transferring,
        transferredBytes: (progress * 1000).round(),
        totalBytes: 1000,
        etaRemaining: eta,
      );

  testWidgets('shows Calculating… before any ETA exists, never 0 s',
      (tester) async {
    await initTheme(tester);
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: TransferProgressItem(transfer: running()))));
    expect(find.text('Calculating…'), findsOneWidget);
    expect(find.textContaining('0 s'), findsNothing);
  });

  testWidgets('shows Stalled after 5 s without bytes and hides speed',
      (tester) async {
    await initTheme(tester);
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: TransferProgressItem(
                transfer:
                    running(progress: 0.4, eta: const Duration(seconds: 9))
                        .copyWith(currentSpeedBps: 1024 * 1024)))));
    expect(find.text('Stalled'), findsNothing);
    await tester.pump(const Duration(seconds: 6));
    expect(find.text('Stalled'), findsOneWidget);
    expect(find.text('1.0 MB/s'), findsNothing);
  });

  testWidgets('card exposes phase and percent; only the pill is live',
      (tester) async {
    await initTheme(tester);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: TransferProgressItem(
                transfer: running(
                    progress: 0.45, eta: const Duration(seconds: 9))))));
    final card =
        tester.getSemantics(find.bySemanticsLabel(RegExp('big.iso')).first);
    expect(card.value, '45%');
    expect(card.label, contains('big.iso'));
    handle.dispose();
    await tester.pumpWidget(const SizedBox());
  });
}
