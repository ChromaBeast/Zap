import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/core/widgets/empty_state_widget.dart';

void main() {
  group('EmptyStateWidget Tests', () {
    testWidgets('renders with title and message', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
          body: EmptyStateWidget(
            title: 'No Items',
            message: 'There are no items to display',
            icon: Icons.inbox_outlined,
          ),
        ),
      ));

      expect(find.text('No Items'), findsOneWidget);
      expect(find.text('There are no items to display'), findsOneWidget);
    });

    testWidgets('shows icon when provided', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
          body: EmptyStateWidget(
            title: 'Empty',
            message: 'Nothing here',
            icon: Icons.inbox,
          ),
        ),
      ));

      expect(find.byIcon(Icons.inbox), findsOneWidget);
    });

    testWidgets('shows action button when provided', (WidgetTester tester) async {
      bool actionCalled = false;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: EmptyStateWidget(
            title: 'Empty',
            message: 'Nothing here',
            icon: Icons.inbox,
            actionLabel: 'Add Item',
            onAction: () => actionCalled = true,
          ),
        ),
      ));

      expect(find.text('Add Item'), findsOneWidget);
      await tester.tap(find.text('Add Item'));
      expect(actionCalled, true);
    });
  });
}
