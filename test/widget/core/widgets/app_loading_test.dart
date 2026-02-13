import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/core/widgets/app_loading.dart';

void main() {
  group('AppLoading Widget Tests', () {
    testWidgets('renders CircularProgressIndicator', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppLoading(),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('displays message when provided', (WidgetTester tester) async {
      const testMessage = 'Loading data...';
      
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppLoading(message: testMessage),
          ),
        ),
      );

      expect(find.text(testMessage), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('does not display message when not provided', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppLoading(),
          ),
        ),
      );

      expect(find.byType(Text), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('renders as full screen when isFullScreen is true', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AppLoading(isFullScreen: true),
        ),
      );

      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('does not render Scaffold when isFullScreen is false', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppLoading(isFullScreen: false),
          ),
        ),
      );

      // Should find only one Scaffold (the parent one)
      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('centers content correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppLoading(),
          ),
        ),
      );

      final center = find.byType(Center);
      expect(center, findsOneWidget);
      
      final column = find.byType(Column);
      expect(column, findsOneWidget);
      
      final columnWidget = tester.widget<Column>(column);
      expect(columnWidget.mainAxisAlignment, MainAxisAlignment.center);
      expect(columnWidget.mainAxisSize, MainAxisSize.min);
    });

    testWidgets('message has correct spacing from indicator', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppLoading(message: 'Loading...'),
          ),
        ),
      );

      final sizedBox = find.descendant(
        of: find.byType(Column),
        matching: find.byType(SizedBox),
      );
      
      expect(sizedBox, findsOneWidget);
      final sizedBoxWidget = tester.widget<SizedBox>(sizedBox);
      expect(sizedBoxWidget.height, 16);
    });

    testWidgets('handles long messages without overflow', (WidgetTester tester) async {
      const longMessage = 'This is a very long loading message that should not cause any overflow issues in the widget';
      
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppLoading(message: longMessage),
          ),
        ),
      );

      expect(find.text(longMessage), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
