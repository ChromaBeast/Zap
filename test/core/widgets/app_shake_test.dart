import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/widgets/app_shake.dart';
import 'package:zap/core/widgets/app_text_field.dart';

const _boxKey = ValueKey('shaken');

Future<void> _pump(
  WidgetTester tester,
  Object? trigger, {
  bool reduced = false,
}) {
  return tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(disableAnimations: reduced),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: AppShake(
            trigger: trigger,
            child: const SizedBox(key: _boxKey, width: 40, height: 40),
          ),
        ),
      ),
    ),
  );
}

double _dx(WidgetTester tester) => tester.getTopLeft(find.byKey(_boxKey)).dx;

void main() {
  test('shake starts and settles at rest', () {
    expect(AppShake.offsetAt(0, 8), 0);
    expect(AppShake.offsetAt(1, 8), 0);
    final peak = List.generate(99, (i) => AppShake.offsetAt((i + 1) / 100, 8))
        .map((v) => v.abs())
        .reduce((a, b) => a > b ? a : b);
    expect(peak, greaterThan(4));
    expect(peak, lessThanOrEqualTo(8));
  });

  testWidgets('shakes when the trigger changes, then comes to rest',
      (tester) async {
    await _pump(tester, null);
    final rest = _dx(tester);

    await _pump(tester, 1);
    await tester.pump(AppMotion.shake ~/ 12);
    expect(_dx(tester), isNot(rest));

    await tester.pump(AppMotion.shake);
    expect(_dx(tester), rest);
  });

  testWidgets('shakeOnMount shakes a widget that arrives already failed',
      (tester) async {
    await tester.pumpWidget(const Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: SizedBox(key: _boxKey, width: 40, height: 40)),
    ));
    final rest = _dx(tester);
    await tester.pumpWidget(const MediaQuery(
      data: MediaQueryData(),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: AppShake(
            trigger: 1,
            shakeOnMount: true,
            child: SizedBox(key: _boxKey, width: 40, height: 40),
          ),
        ),
      ),
    ));
    await tester.pump(AppMotion.shake ~/ 12);
    expect(_dx(tester), isNot(rest));
    await tester.pump(AppMotion.shake);
    expect(_dx(tester), rest);
  });

  testWidgets('the same trigger does not shake twice', (tester) async {
    await _pump(tester, 1);
    final rest = _dx(tester);
    await _pump(tester, 1);
    await tester.pump(AppMotion.shake ~/ 12);
    expect(_dx(tester), rest);
  });

  testWidgets('reduced motion never moves', (tester) async {
    await _pump(tester, null, reduced: true);
    final rest = _dx(tester);
    await _pump(tester, 1, reduced: true);
    await tester.pump(AppMotion.shake ~/ 12);
    expect(_dx(tester), rest);
  });

  testWidgets('a failed submit shakes the text field each time',
      (tester) async {
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Form(
          key: formKey,
          child: AppTextField(
            label: 'Email',
            validator: (value) => 'Required',
          ),
        ),
      ),
    ));
    Offset fieldOrigin() => tester.getTopLeft(find.byType(TextFormField));
    final rest = fieldOrigin();

    for (var attempt = 0; attempt < 2; attempt++) {
      formKey.currentState!.validate();
      await tester.pump();
      await tester.pump(AppMotion.shake ~/ 12);
      expect(fieldOrigin(), isNot(rest), reason: 'attempt $attempt');
      await tester.pump(AppMotion.shake);
      expect(fieldOrigin(), rest);
    }
  });
}
