import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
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

    await tester.tap(find.text('Send files'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
