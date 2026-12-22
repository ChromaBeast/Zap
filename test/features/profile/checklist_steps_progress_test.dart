import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/profile/models/setup_item.dart';
import 'package:zap/features/profile/widgets/checklist/checklist_steps.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

SetupItem _item(String title, {required bool complete}) => SetupItem(
      title: title,
      subtitle: '$title subtitle',
      complete: complete,
      icon: Icons.check,
      action: () async {},
    );

Future<void> _pump(
        WidgetTester tester, List<SetupItem> items, ThemeData theme) =>
    tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: SingleChildScrollView(
            child: ChecklistSteps(items: items, onRefresh: () {}),
          ),
        ),
      ),
    );

void main() {
  for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
    final name = theme == AppTheme.lightTheme ? 'light' : 'dark';

    testWidgets('shows one segment per step while unfinished ($name)', (
      tester,
    ) async {
      await _pump(
          tester,
          [
            _item('Storage', complete: true),
            _item('Camera', complete: false),
            _item('Nearby', complete: false),
            _item('Alerts', complete: true),
          ],
          theme);
      for (var i = 0; i < 4; i++) {
        expect(find.byKey(ValueKey('checklist-segment-$i')), findsOneWidget);
      }
      expect(find.byKey(const ValueKey('checklist-segment-4')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('hides the segments once every step is done ($name)', (
      tester,
    ) async {
      await _pump(
          tester,
          [
            _item('Storage', complete: true),
            _item('Camera', complete: true),
          ],
          theme);
      expect(find.byKey(const ValueKey('checklist-segment-0')), findsNothing);
      expect(find.byIcon(LucideIcons.circle_check), findsOneWidget);
    });
  }
}
