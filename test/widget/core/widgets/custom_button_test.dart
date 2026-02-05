import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/core/widgets/custom_button.dart';

void main() {
  group('CustomButton Widget Tests', () {
    testWidgets('renders text correctly', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
          body: CustomButton(text: 'Test Button'),
        ),
      ));

      expect(find.text('Test Button'), findsOneWidget);
    });

    testWidgets('calls onPressed when tapped', (WidgetTester tester) async {
      bool pressed = false;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: CustomButton(
            text: 'Tap Me',
            onPressed: () => pressed = true,
          ),
        ),
      ));

      await tester.tap(find.byType(CustomButton));
      expect(pressed, true);
    });

    testWidgets('shows loading indicator when isLoading is true',
        (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
          body: CustomButton(
            text: 'Loading',
            isLoading: true,
          ),
        ),
      ));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loading'), findsNothing);
    });

    testWidgets('is disabled when isLoading is true',
        (WidgetTester tester) async {
      bool pressed = false;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: CustomButton(
            text: 'Disabled',
            isLoading: true,
            onPressed: () => pressed = true,
          ),
        ),
      ));

      await tester.tap(find.byType(CustomButton));
      expect(pressed, false);
    });

    testWidgets('renders icon when provided', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
          body: CustomButton(
            text: 'With Icon',
            icon: Icons.add,
          ),
        ),
      ));

      expect(find.byIcon(Icons.add), findsOneWidget);
    });
  });
}
