import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/app_shell/widgets/quick_actions_sheet.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';
import 'package:zap/features/transfers/shared/widgets/sections/action_buttons_section.dart';
import 'package:zap/features/transfers/shared/widgets/sections/device_picker_empty_card.dart';
import 'package:zap/shared/state/zap.dart';

/// The Share menu is the single entry point for Send, Show QR and Scan QR.
void main() {
  tearDown(() async => Zap.reset());

  Future<_Workflow> pumpSheet(WidgetTester tester, ThemeData theme) async {
    final workflow = _Workflow();
    await tester.pumpWidget(ProviderScope(
      overrides: [remoteShareWorkflowProvider.overrideWithValue(workflow)],
      child: MaterialApp(
        theme: theme,
        home: const Scaffold(body: QuickActionsSheet()),
      ),
    ));
    return workflow;
  }

  for (final (name, theme) in [
    ('light', AppTheme.lightTheme),
    ('dark', AppTheme.darkTheme),
  ]) {
    testWidgets('Share menu offers Send and Show QR in $name theme',
        (tester) async {
      await pumpSheet(tester, theme);
      expect(find.text('Send files'), findsOneWidget);
      expect(find.text('Show QR code'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Home keeps Send but no QR cards in $name theme',
        (tester) async {
      for (final width in [390.0, 900.0]) {
        await tester.pumpWidget(MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Center(
              child:
                  SizedBox(width: width, child: const ActionButtonsSection()),
            ),
          ),
        ));
        expect(find.text('Send files'), findsOneWidget);
        expect(find.text('Show QR code'), findsNothing);
        expect(find.text('Scan QR'), findsNothing);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('empty recipient card has no Scan QR button in $name theme',
        (tester) async {
      for (final mode in TransferSendMode.values) {
        await tester.pumpWidget(MaterialApp(
          theme: theme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: DevicePickerEmptyCard(mode: mode, onUseRemote: () {}),
            ),
          ),
        ));
        expect(find.text('Scan QR'), findsNothing);
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('Send in the Share menu starts the send flow', (tester) async {
    final workflow = await pumpSheet(tester, AppTheme.lightTheme);
    await tester.tap(find.text('Send files'));
    await tester.pump();
    expect(workflow.sends, 1);
  });
}

class _Workflow extends Fake implements RemoteShareWorkflow {
  int sends = 0;

  @override
  void onInit() {}

  @override
  void onClose() {}

  @override
  Future<void> beginUnifiedSendFlow() async {
    sends++;
  }
}
