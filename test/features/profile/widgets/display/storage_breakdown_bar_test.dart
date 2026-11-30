import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/profile/widgets/display/storage_breakdown_bar.dart';

void main() {
  testWidgets('draws one coloured segment per non-empty kind and a legend',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: StorageBreakdownBar(segments: [
          StorageSegment('Videos', 600, Colors.blue),
          StorageSegment('Images', 300, Colors.purple),
          StorageSegment('Docs', 0, Colors.teal),
        ]),
      ),
    ));
    expect(find.text('Videos'), findsOneWidget);
    expect(find.text('Images'), findsOneWidget);
    expect(find.text('Docs'), findsOneWidget);
    // Empty kinds keep their legend entry but get no bar segment.
    final bar = find.descendant(
        of: find.byType(ClipRRect), matching: find.byType(ColoredBox));
    expect(bar, findsNWidgets(2));
    expect(tester.getSize(bar.first).height, 8);
  });

  testWidgets('shows nothing when there is nothing to chart', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: StorageBreakdownBar(
            segments: [StorageSegment('Videos', 0, Colors.blue)]),
      ),
    ));
    expect(find.text('Videos'), findsNothing);
  });
}
