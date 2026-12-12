import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/app/theme/theme_settings_state.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog.dart';

import '../../get_storage_test_support.dart';

void main() {
  final toasts = <String>[];
  late void Function(String) originalToast;

  setUp(() {
    toasts.clear();
    originalToast = TransferAcceptDialog.showDismissedToast;
    TransferAcceptDialog.showDismissedToast = toasts.add;
  });
  tearDown(() async {
    TransferAcceptDialog.showDismissedToast = originalToast;
    await Zap.reset();
  });

  /// Opens the dialog from a button and returns the pending decision.
  Future<Future<TransferAcceptDecision?>> open(
    WidgetTester tester, {
    bool selected = true,
    Future<void>? dismissWhen,
    String fileName = 'notes.pdf',
    VoidCallback? onDeclined,
  }) async {
    final storage =
        await tester.runAsync(() => initTestStorage('accept_dialog_test'));
    Zap.put<ThemeSettingsState>(ThemeSettingsState(storage: storage!));
    late Future<TransferAcceptDecision?> result;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => result = showDialog<TransferAcceptDecision>(
            context: context,
            barrierDismissible: false,
            builder: (_) => TransferAcceptDialog(
              titleText: 'Incoming file',
              senderLabel: 'From Asha',
              summaryName: 'notes.pdf',
              sizeLabel: '1 KB',
              fileOptions: [
                TransferAcceptFileOption(
                  id: 'notes',
                  name: fileName,
                  size: 1024,
                  initiallySelected: selected,
                ),
              ],
              initialDirectory: '/downloads',
              initialDuplicatePolicy: DuplicateNamePolicy.rename,
              dismissWhen: dismissWhen,
              onDeclined: onDeclined,
            ),
          ),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return result;
  }

  AppButton primary(WidgetTester tester) => tester.widget<AppButton>(
        find.byKey(const ValueKey('transfer_accept_primary')),
      );

  testWidgets('shows a warning only when a file looks risky', (tester) async {
    const warning = ValueKey('transfer_accept_risky_warning');
    await open(tester, fileName: 'installer.apk');
    expect(find.byKey(warning), findsOneWidget);
    await tester.tap(find.text('Reject'));
    await tester.pumpAndSettle();

    await open(tester);
    expect(find.byKey(warning), findsNothing);
  });

  testWidgets('onDeclined fires on Decline but not on sender cancel',
      (tester) async {
    var declined = 0;
    final gone = Completer<void>();
    final result =
        await open(tester, dismissWhen: gone.future, onDeclined: () => declined++);
    gone.complete();
    await tester.pumpAndSettle();
    expect(await result, isNull);
    expect(declined, 0);

    final second = await open(tester, onDeclined: () => declined++);
    await tester.tap(find.text('Reject'));
    await tester.pumpAndSettle();
    expect(await second, isNull);
    expect(declined, 1);
  });

  testWidgets('primary is disabled until a file is selected', (tester) async {
    final result = await open(tester, selected: false);
    expect(primary(tester).onTap, isNull);
    expect(primary(tester).label, 'Accept selected');

    await tester.tap(find.text('notes.pdf').last);
    await tester.pump();
    expect(primary(tester).onTap, isNotNull);

    await tester.tap(find.byKey(const ValueKey('transfer_accept_primary')));
    await tester.pumpAndSettle();
    final decision = await result;
    expect(decision?.acceptedFileIds, ['notes']);
  });

  testWidgets('closes itself with a toast when the sender cancels',
      (tester) async {
    final senderCancelled = Completer<void>();
    final result = await open(tester, dismissWhen: senderCancelled.future);
    expect(find.byType(TransferAcceptDialog), findsOneWidget);

    senderCancelled.complete();
    await tester.pumpAndSettle();

    expect(find.byType(TransferAcceptDialog), findsNothing);
    expect(await result, isNull);
    expect(toasts, ['Sender cancelled']);
  });

  testWidgets('a decision made first ignores a later cancel', (tester) async {
    final senderCancelled = Completer<void>();
    final result = await open(tester, dismissWhen: senderCancelled.future);
    await tester.tap(find.byKey(const ValueKey('transfer_accept_primary')));
    await tester.pumpAndSettle();
    senderCancelled.complete();
    await tester.pumpAndSettle();

    expect((await result)?.acceptedFileIds, ['notes']);
    expect(toasts, isEmpty);
    expect(find.text('open'), findsOneWidget);
  });

  test('offer watch marks gone on a matching listener event', () {
    final listeners = <void Function(String)>[];
    final offer = TransferOfferWatch()
      ..watchListener<String>(
        add: listeners.add,
        remove: listeners.remove,
        isGoneEvent: (id) => id == 'mine',
      );
    for (final l in List.of(listeners)) {
      l('other');
    }
    expect(offer.isGone, isFalse);
    for (final l in List.of(listeners)) {
      l('mine');
    }
    expect(offer.isGone, isTrue);
    expect(listeners, isEmpty);
  });
}
