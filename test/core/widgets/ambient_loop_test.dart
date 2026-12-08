import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_page_body.dart';
import 'package:zap/core/widgets/app_scaffold.dart';

void main() {
  void reduceMotion(WidgetTester tester) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  Widget host(Widget child) => MaterialApp(home: child);

  for (final entry in <String, Widget Function(AmbientMode)>{
    'AppScaffold': (m) => AppScaffold(ambient: m, body: const SizedBox()),
    'AppPageBody': (m) =>
        Scaffold(body: AppPageBody(ambient: m, child: const SizedBox())),
  }.entries) {
    group(entry.key, () {
      testWidgets('breathe plays one cycle then stops', (tester) async {
        await tester.pumpWidget(host(entry.value(AmbientMode.breathe)));
        await tester.pump(const Duration(seconds: 1));
        expect(tester.hasRunningAnimations, isTrue);
        await tester.pump(const Duration(seconds: 9));
        expect(tester.hasRunningAnimations, isFalse);
        await tester.pumpAndSettle();
      });

      testWidgets('pulse keeps looping', (tester) async {
        await tester.pumpWidget(host(entry.value(AmbientMode.pulse)));
        await tester.pump(const Duration(seconds: 30));
        expect(tester.hasRunningAnimations, isTrue);
      });

      testWidgets('switching to pulse mid-cycle keeps looping', (tester) async {
        await tester.pumpWidget(host(entry.value(AmbientMode.breathe)));
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpWidget(host(entry.value(AmbientMode.pulse)));
        await tester.pump(const Duration(seconds: 30));
        expect(tester.hasRunningAnimations, isTrue);
      });

      testWidgets('reduced motion never starts the ambient', (tester) async {
        reduceMotion(tester);
        await tester.pumpWidget(host(entry.value(AmbientMode.breathe)));
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.hasRunningAnimations, isFalse);
        await tester.pumpWidget(host(entry.value(AmbientMode.pulse)));
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.hasRunningAnimations, isFalse);
      });
    });
  }

  testWidgets('AppPageBody isolates the ambient repaint', (tester) async {
    await tester
        .pumpWidget(host(Scaffold(body: AppPageBody(child: const SizedBox()))));
    expect(
      find.descendant(
          of: find.byType(AppPageBody), matching: find.byType(RepaintBoundary)),
      findsWidgets,
    );
  });
}
