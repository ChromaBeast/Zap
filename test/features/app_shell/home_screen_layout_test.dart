import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/shared/state/app_runtime.dart';

void main() {
  testWidgets('ZapEntranceStagger visibility test',
      (WidgetTester tester) async {
    Zap.testMode = true;

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ZapPageBody(
            ambient: AmbientMode.breathe,
            child: Center(
              child: ZapEntranceStagger(
                child: Text('STAGGERED TEXT'),
              ),
            ),
          ),
        ),
      ),
    );

    // Initial frame: Opacity should be 0.0
    final opacityFinder = find.byType(Opacity);
    expect(opacityFinder, findsOneWidget);
    Opacity opacityWidget = tester.widget<Opacity>(opacityFinder);
    expect(opacityWidget.opacity, 0.0);

    // Pump to trigger animation start
    await tester.pump();
    // Pump 500ms (duration of stagger animation is 350ms normal)
    await tester.pump(const Duration(milliseconds: 500));

    // After animation: Opacity should be 1.0
    opacityWidget = tester.widget<Opacity>(opacityFinder);
    expect(opacityWidget.opacity, 1.0);
  });
}
