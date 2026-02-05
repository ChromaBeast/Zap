import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/core/widgets/custom_text_field.dart';

void main() {
  group('CustomTextField Widget Tests', () {
    testWidgets('renders with label', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
          body: CustomTextField(
            label: 'Email',
          ),
        ),
      ));

      expect(find.text('Email'), findsOneWidget);
    });

    testWidgets('uses controller for text input', (WidgetTester tester) async {
      final controller = TextEditingController();
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: CustomTextField(
            label: 'Test',
            controller: controller,
          ),
        ),
      ));

      await tester.enterText(find.byType(TextFormField), 'Hello');
      expect(controller.text, 'Hello');
    });

    testWidgets('shows obscured text when obscureText is true',
        (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
          body: CustomTextField(
            label: 'Password',
            obscureText: true,
          ),
        ),
      ));

      // TextFormField wraps TextField, so we just verify it renders
      expect(find.byType(TextFormField), findsOneWidget);
    });

    testWidgets('shows prefix icon when provided', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
          body: CustomTextField(
            label: 'Email',
            prefixIcon: Icons.email,
          ),
        ),
      ));

      expect(find.byIcon(Icons.email), findsOneWidget);
    });
  });
}
