import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/profile/widgets/display/profile_stats_row.dart';

/// Profile is the one place transfer totals appear (History and the Data &
/// Storage sheet no longer repeat them), so check it in both themes.
void main() {
  for (final (name, theme) in [
    ('light', AppTheme.lightTheme),
    ('dark', AppTheme.darkTheme),
  ]) {
    testWidgets('$name: stats row shows transfers, friends and devices',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Scaffold(
            body: ProfileStatsRow(
              filesShared: 48,
              friendCount: 5,
              deviceCount: 2,
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('48'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
    });
  }
}
