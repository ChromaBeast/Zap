import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/widgets/app_button.dart';
import 'package:zap/features/onboarding/widgets/onboarding_brand_pill.dart';

void main() {
  testWidgets('a button announces its label once and can be activated',
      (tester) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: AppButton(label: 'Send', onTap: () => taps++)),
    ));

    expect(find.bySemanticsLabel('Send'), findsOneWidget);
    final node = tester.getSemantics(find.bySemanticsLabel('Send'));
    expect(node.label, 'Send');
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);

    tester.binding.pipelineOwner.semanticsOwner!
        .performAction(node.id, SemanticsAction.tap);
    await tester.pump();
    expect(taps, 1);
    handle.dispose();
  });

  // Guards the onboarding Skip link, which fades out instead of unmounting.
  testWidgets('a hidden skip button is not announced', (tester) async {
    final handle = tester.ensureSemantics();
    Future<void> pump(bool visible) => tester.pumpWidget(MaterialApp(
          home: Scaffold(
            body: OnboardingSkipButton(visible: visible, onSkip: () {}),
          ),
        ));

    await pump(false);
    expect(find.bySemanticsLabel('Skip'), findsNothing);

    await pump(true);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Skip'), findsOneWidget);
    handle.dispose();
  });
}
