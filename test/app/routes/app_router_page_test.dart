import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zap/app/providers/app_router.dart';

void main() {
  Future<Page<void>> pageFor(
    WidgetTester tester, {
    required TargetPlatform platform,
    bool reduceMotion = false,
  }) async {
    late Page<void> page;
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: Theme(
          data: ThemeData(platform: platform),
          child: Builder(builder: (context) {
            page = zapPushPage(context, const ValueKey('p'), const SizedBox());
            return const SizedBox();
          }),
        ),
      ),
    );
    return page;
  }

  testWidgets('Android push routes use the theme transitions (predictive back)',
      (tester) async {
    final page = await pageFor(tester, platform: TargetPlatform.android);
    expect(page, isA<MaterialPage<void>>());
    expect(page.key, const ValueKey('p'));
  });

  testWidgets('reduced motion and other platforms keep the custom page',
      (tester) async {
    expect(
      await pageFor(tester,
          platform: TargetPlatform.android, reduceMotion: true),
      isA<CustomTransitionPage<void>>(),
    );
    expect(
      await pageFor(tester, platform: TargetPlatform.iOS),
      isA<CustomTransitionPage<void>>(),
    );
  });
}
