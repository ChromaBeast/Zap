import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/widgets/app_button.dart';
import 'package:zap/core/widgets/app_loading_skeleton.dart';
import 'package:zap/core/widgets/app_status_badge.dart';
import 'package:zap/core/widgets/app_status_chip.dart';
import 'package:zap/features/profile/widgets/checklist/checklist_skeleton.dart';
import 'package:zap/shared/widgets/feedback/app_loading.dart';

void main() {
  void reduceMotion(WidgetTester tester) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  Widget host(Widget child) =>
      MaterialApp(home: Scaffold(body: Center(child: child)));

  // A looping controller never settles; parked loops let pumpAndSettle finish.
  testWidgets('looping indicators rest under reduced motion', (tester) async {
    reduceMotion(tester);
    await tester.pumpWidget(host(const Column(children: [
      AppLoading(),
      AppLoadingSkeleton(height: 24),
      AppStatusBadge(status: AppStatus.pending),
      AppButton(label: 'Send', loading: true),
    ])));
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('looping indicators animate when motion is allowed',
      (tester) async {
    await tester.pumpWidget(host(const AppLoading()));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('loaders announce the busy state once', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(host(const AppLoading(message: 'Signing in')));
    expect(find.bySemanticsLabel('Signing in'), findsOneWidget);

    await tester.pumpWidget(host(const ChecklistSkeleton()));
    expect(find.bySemanticsLabel('Loading…'), findsOneWidget);
    handle.dispose();
  });
}
