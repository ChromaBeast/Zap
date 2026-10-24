import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/auth/widgets/auth_shell.dart';

const _wordmarkKey = ValueKey('auth-background-wordmark');
const _fieldKey = ValueKey('auth-test-field');

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('wordmark clears the form at every size in $brightness',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      for (final width in [320.0, 390.0, 768.0, 1024.0, 1280.0, 1920.0]) {
        tester.view.physicalSize = Size(width, 900);
        await tester.pumpWidget(_page(brightness));
        await tester.pumpAndSettle();

        final wordmark = tester.getRect(find.byKey(_wordmarkKey));
        final heading = tester.getRect(find.text('Sign in'));
        final field = tester.getRect(find.byKey(_fieldKey));
        expect(wordmark.overlaps(heading), isFalse, reason: 'width=$width');
        expect(wordmark.overlaps(field), isFalse, reason: 'width=$width');
        expect(wordmark.right, greaterThan(width),
            reason: 'The wordmark should be cropped at the viewport edge.');
        expect(tester.takeException(), isNull, reason: 'width=$width');
      }
    });
  }

  testWidgets('decoration hides for the keyboard and short windows',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpWidget(_page(Brightness.light));
    await tester.pumpAndSettle();
    expect(find.byKey(_wordmarkKey), findsOneWidget);

    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    expect(find.byKey(_wordmarkKey), findsNothing);

    tester.view.viewInsets = const FakeViewPadding();
    await tester.pumpAndSettle();
    expect(find.byKey(_wordmarkKey), findsOneWidget);

    // A keyboard can leave enough room that the short-window rule won't apply.
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.viewInsets = const FakeViewPadding(bottom: 200);
    await tester.pumpAndSettle();
    expect(find.byKey(_wordmarkKey), findsNothing);

    tester.view.viewInsets = const FakeViewPadding();
    tester.view.physicalSize = const Size(1280, 520);
    await tester.pumpAndSettle();
    expect(find.byKey(_wordmarkKey), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('decoration stays out of semantics and allows form interaction',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final semantics = tester.ensureSemantics();
    try {
      await tester.pumpWidget(_page(Brightness.light));
      await tester.pumpAndSettle();

      // Only the real brand in the header is announced.
      expect(find.bySemanticsLabel(RegExp(r'\bZap\b')), findsOneWidget);
      await tester.enterText(find.byKey(_fieldKey), 'hello@example.com');
      expect(find.text('hello@example.com'), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      semantics.dispose();
    }
  });
}

Widget _page(Brightness brightness) => MaterialApp(
      theme: ThemeData(brightness: brightness),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.5),
          ),
          child: const AuthShell(
            title: 'Sign in',
            subtitle: 'Pick up where you left off.',
            form: TextField(
              key: _fieldKey,
              decoration: InputDecoration(labelText: 'Email'),
            ),
          ),
        ),
      ),
    );
