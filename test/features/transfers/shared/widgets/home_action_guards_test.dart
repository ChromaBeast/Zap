import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/app_shell/widgets/first_transfer_card.dart';
import 'package:zap/features/transfers/shared/widgets/sections/action_buttons_section.dart';

void main() {
  testWidgets('ActionButtonsSection does not throw when workflow is missing',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ActionButtonsSection(),
        ),
      ),
    );

    await tester.tap(find.text('Send Files'));
    await tester.pump();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Friends'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('FirstTransferCard does not throw when workflow is missing',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: FirstTransferCard(),
        ),
      ),
    );

    await tester.tap(find.text('Start Transfer'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
