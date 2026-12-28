import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/shared/widgets/dialogs/nearby_code_dialog.dart';

void main() {
  /// Opens the dialog; the returned list gets its result once it closes.
  Future<List<bool?>> open(
    WidgetTester tester, {
    String? code,
    Future<bool>? receiverAnswer,
  }) async {
    final results = <bool?>[];
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => results.add(await showDialog<bool>(
            context: context,
            builder: (_) => NearbyCodeDialog(
              peerName: 'Ava',
              code: code,
              receiverAnswer: receiverAnswer,
            ),
          )),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return results;
  }

  /// Not pumpAndSettle: the waiting button animates until the answer.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('confirming waits for the receiver to accept', (tester) async {
    final answer = Completer<bool>();
    final results =
        await open(tester, code: 'A1B2C', receiverAnswer: answer.future);
    expect(find.text('A1B2C'), findsOneWidget);
    await tester.tap(find.text('Code matches'));
    await settle(tester);
    expect(results, isEmpty);

    answer.complete(true);
    await settle(tester);
    expect(results, [true]);
  });

  testWidgets('confirming closes at once when the receiver accepted first',
      (tester) async {
    final answer = Completer<bool>();
    final results =
        await open(tester, code: 'A1B2C', receiverAnswer: answer.future);
    answer.complete(true);
    await settle(tester);
    expect(results, isEmpty);
    await tester.tap(find.text('Code matches'));
    await settle(tester);
    expect(results, [true]);
  });

  testWidgets('closes when the receiver declines', (tester) async {
    final answer = Completer<bool>();
    final results =
        await open(tester, code: 'A1B2C', receiverAnswer: answer.future);
    answer.complete(false);
    await settle(tester);
    expect(results, [null]);
  });

  testWidgets('without a code it warns and can be cancelled', (tester) async {
    final results = await open(tester);
    expect(find.text('Not verified'), findsOneWidget);
    expect(find.textContaining('older version of Zap'), findsOneWidget);
    expect(find.text('Send anyway'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(results, [false]);
  });

  testWidgets('without a code the sender can still send', (tester) async {
    final results = await open(tester);
    await tester.tap(find.text('Send anyway'));
    await settle(tester);
    expect(results, [true]);
  });
}
