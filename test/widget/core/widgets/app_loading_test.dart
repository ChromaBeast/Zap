import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/core/widgets/app_loading.dart';

void main() {
  group('AppLoading Widget Tests', () {
    testWidgets('renders CircularProgressIndicator', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
          body: AppLoading(),
        ),
      ));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows message when provided', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
          body: AppLoading(message: 'Loading data...'),
        ),
      ));

      expect(find.text('Loading data...'), findsOneWidget);
    });

    testWidgets('centers content', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
          body: AppLoading(),
        ),
      ));

      expect(find.byType(Center), findsWidgets);
    });
  });
}
