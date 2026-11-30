import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/auth/widgets/auth_text_field.dart';
import 'package:zap/core/widgets/app_text_field.dart';

void main() {
  for (final scale in [1.0, 2.0]) {
    for (final dark in [false, true]) {
      testWidgets('prefix stays centered at $scale, dark=$dark',
          (tester) async {
        final form = GlobalKey<FormState>();
        await tester.pumpWidget(MaterialApp(
          theme: dark ? ThemeData.dark() : ThemeData.light(),
          home: Scaffold(
              body: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: Form(
                key: form,
                child: const AuthTextField(
                  label: 'Username',
                  hint: 'your_handle',
                  prefixIcon: Text('@'),
                  validator: _validate,
                )),
          )),
        ));
        void check() {
          final prefix = tester.getCenter(find.text('@'));
          final editable = tester.getCenter(find.byType(EditableText));
          expect((prefix.dy - editable.dy).abs(), lessThanOrEqualTo(2));
          expect(tester.takeException(), isNull);
        }

        check();
        await tester.tap(find.byType(TextFormField));
        await tester.enterText(find.byType(TextFormField), 'user_name');
        await tester.pumpAndSettle();
        check();
        form.currentState!.validate();
        await tester.pumpAndSettle();
        check();
      });
    }
  }
  for (final enabled in [true, false]) {
    testWidgets('Hindi prefix and suffix at 2x, enabled=$enabled',
        (tester) async {
      const prefixKey = Key('prefix');
      const suffixKey = Key('suffix');
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: Colors.black),
        home: Scaffold(
            body: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: AppTextField(
            enabled: enabled,
            label: 'उपयोगकर्ता नाम',
            hint: 'अपना नाम दर्ज करें',
            errorText: 'यह उपयोगकर्ता नाम उपलब्ध नहीं है',
            prefixIcon: const Text('@', key: prefixKey),
            suffixIcon: const Icon(Icons.check, key: suffixKey),
          ),
        )),
      ));
      final center = tester.getCenter(find.byType(EditableText)).dy;
      for (final key in [prefixKey, suffixKey]) {
        expect((tester.getCenter(find.byKey(key)).dy - center).abs(),
            lessThanOrEqualTo(2));
      }
      expect(tester.takeException(), isNull);
    });
  }
}

String? _validate(String? value) => 'Choose an available username';
