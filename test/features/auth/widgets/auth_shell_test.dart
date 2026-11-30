import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/auth/widgets/auth_back_link.dart';
import 'package:zap/features/auth/widgets/auth_shell.dart';

const _panelKey = ValueKey('auth-brand-panel');

void main() {
  Future<void> pump(WidgetTester tester, Size size, {Widget? leading}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: AuthShell(
        title: 'Sign in',
        subtitle: 'Pick up where you left off.',
        leading: leading,
        form: const TextField(),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('phones show the brand row and no brand panel', (tester) async {
    await pump(tester, const Size(390, 844));
    expect(find.byKey(_panelKey), findsNothing);
    expect(find.text('Zap'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('wide windows split into brand panel and form', (tester) async {
    await pump(tester, const Size(1440, 900));
    expect(find.byKey(_panelKey), findsOneWidget);
    // The header drops its brand row; the panel carries the only wordmark.
    expect(find.text('Zap'), findsOneWidget);
    final panel = tester.getRect(find.byKey(_panelKey));
    final title = tester.getRect(find.text('Sign in'));
    expect(title.left, greaterThan(panel.right));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a leading back link replaces the brand row', (tester) async {
    var tapped = false;
    await pump(
      tester,
      const Size(390, 844),
      leading:
          AuthBackLink(label: 'Back to sign in', onTap: () => tapped = true),
    );
    expect(find.text('Zap'), findsNothing);
    await tester.tap(find.text('Back to sign in'));
    expect(tapped, isTrue);
  });
}
