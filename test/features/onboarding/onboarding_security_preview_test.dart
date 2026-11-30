import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/onboarding/widgets/previews/onboarding_security_preview.dart';

void main() {
  testWidgets('shows the sample code inside the verify-device step',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 320,
            height: 240,
            child: OnboardingSecurityPreview(
              accentColor: Colors.green,
              progress: 1,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Verify nearby device'), findsOneWidget);
    expect(
      find.text("Compare this code with Alex's Pixel 9 before sending."),
      findsOneWidget,
    );
    expect(find.text('849'), findsOneWidget);
    expect(find.text('201'), findsOneWidget);
    expect(find.text('Code matches'), findsOneWidget);
    expect(find.textContaining('Safety Code'), findsNothing);
    expect(find.textContaining('never leave your local network'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
