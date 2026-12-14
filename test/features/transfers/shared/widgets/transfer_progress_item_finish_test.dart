import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/app/theme/theme_settings_state.dart';
import 'package:zap/features/transfers/shared/widgets/transfer/transfer_progress_item.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/state/zap.dart';

import '../../../../shared/get_storage_test_support.dart';

const _finish = Duration(milliseconds: 300);

ActiveTransfer _transfer(TransferUiPhase phase) => ActiveTransfer(
      id: 'finish-moment',
      fileName: 'photo.jpg',
      status: phase == TransferUiPhase.completed ? 'Completed' : 'Sending…',
      progress: phase == TransferUiPhase.completed ? 1.0 : 0.9,
      isDownload: false,
      phase: phase,
    );

Future<void> _pump(
  WidgetTester tester,
  TransferUiPhase phase, {
  bool reduced = false,
}) {
  return tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: TransferProgressItem(transfer: _transfer(phase)),
          ),
        ),
      ),
    ),
  );
}

/// The tile under the check icon is scaled while the pop plays. Other
/// transforms above it (the route, the card) sit at 1, so the largest scale
/// among the check's ancestors is the pop's.
double _checkScale(WidgetTester tester) {
  final scales = tester.widgetList<Transform>(find.ancestor(
    of: find.byIcon(LucideIcons.check),
    matching: find.byType(Transform),
  ));
  return scales
      .map((t) => t.transform.getMaxScaleOnAxis())
      .reduce((a, b) => a > b ? a : b);
}

void main() {
  tearDown(() async {
    await Zap.reset();
  });

  Future<void> initTheme(WidgetTester tester) async {
    final storage =
        await tester.runAsync(() => initTestStorage('finish_moment_test'));
    Zap.put<ThemeSettingsState>(ThemeSettingsState(storage: storage!));
  }

  testWidgets('a live finish pops the check past full size, then settles',
      (tester) async {
    await initTheme(tester);
    await _pump(tester, TransferUiPhase.transferring);
    expect(find.byIcon(LucideIcons.check), findsNothing);

    await _pump(tester, TransferUiPhase.completed);
    await tester.pump();
    await tester.pump(_finish * 0.6);
    expect(find.byIcon(LucideIcons.check), findsOneWidget);
    expect(_checkScale(tester), greaterThan(1.05));

    await tester.pump(_finish);
    expect(_checkScale(tester), closeTo(1, 0.001));
  });

  testWidgets('a card built already finished shows the check at rest',
      (tester) async {
    await initTheme(tester);
    await _pump(tester, TransferUiPhase.completed);
    expect(find.byIcon(LucideIcons.check), findsOneWidget);
    expect(_checkScale(tester), closeTo(1, 0.001));
  });

  testWidgets('reduced motion cross-fades without the pop', (tester) async {
    await initTheme(tester);
    await _pump(tester, TransferUiPhase.transferring, reduced: true);
    await _pump(tester, TransferUiPhase.completed, reduced: true);
    await tester.pump();
    await tester.pump(_finish * 0.6);
    expect(_checkScale(tester), closeTo(1, 0.001));
  });
}
