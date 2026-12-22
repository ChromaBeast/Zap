import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/widgets/keyboard_safe_target.dart';

void main() {
  testWidgets('focusing the field scrolls the target into view',
      (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SizedBox(
          height: 400,
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 500),
                TextField(focusNode: focus),
                const SizedBox(height: 50),
                KeyboardSafeTarget(
                  focusNode: focus,
                  child: const Text('Submit'),
                ),
              ],
            ),
          ),
        ),
      ),
    ));

    expect(tester.getRect(find.text('Submit')).top, greaterThan(400));
    focus.requestFocus();
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('Submit')).bottom, lessThanOrEqualTo(400));
  });

  testWidgets('opening the keyboard keeps the target above it',
      (tester) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 300),
              TextField(focusNode: focus),
              const SizedBox(height: 50),
              KeyboardSafeTarget(
                focusNode: focus,
                child: const Text('Submit'),
              ),
            ],
          ),
        ),
      ),
    ));
    focus.requestFocus();
    await tester.pumpAndSettle();

    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('Submit')).bottom, lessThanOrEqualTo(300));
  });
}
