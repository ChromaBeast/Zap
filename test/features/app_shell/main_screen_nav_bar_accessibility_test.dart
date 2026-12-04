import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/features/app_shell/models/nav_badge_state.dart';
import 'package:zap/features/app_shell/widgets/main_screen_nav_bar.dart';

void main() {
  Widget bar({double textScale = 1, int requests = 0}) => MediaQuery(
        data: MediaQueryData(
          size: const Size(390, 844),
          textScaler: TextScaler.linear(textScale),
        ),
        child: MaterialApp(
          home: Scaffold(
            bottomNavigationBar: MainScreenNavBar(
              selectedIndex: 0,
              onTabSelected: (_) {},
              onQuickActions: () {},
              badges: NavBadgeState(friendsRequests: requests),
            ),
          ),
        ),
      );

  testWidgets('the bar fits its labels at twice the text size', (tester) async {
    await tester.pumpWidget(bar(textScale: 2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('an unread count is part of the tab label', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(bar(requests: 2));
    expect(find.bySemanticsLabel(RegExp(r', 2 new$')), findsOneWidget);
    semantics.dispose();
  });
}
