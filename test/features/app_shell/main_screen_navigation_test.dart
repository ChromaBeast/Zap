import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/app_shell/models/nav_badge_state.dart';
import 'package:zap/features/app_shell/widgets/main_screen_navigation.dart';
import 'package:zap/features/app_shell/widgets/main_screen_nav_bar.dart';
import 'package:zap/features/app_shell/widgets/main_screen_nav_rail.dart';
import '../../shared/get_storage_test_support.dart';

void main() {
  late GetStorage storage;
  setUp(() async => storage = await initTestStorage('desktop_navigation'));

  for (final platform in [TargetPlatform.macOS, TargetPlatform.windows]) {
    testWidgets(
        '$platform sidebar toggles, navigates, and remembers its choice',
        (tester) async {
      tester.view.physicalSize = const Size(900, 520);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var index = 0;
      var quickActions = 0;
      Widget shell() => MaterialApp(
            theme: ThemeData(platform: platform),
            home: StatefulBuilder(builder: (context, update) {
              return MainScreenNavigation(
                storage: storage,
                selectedIndex: index,
                onTabSelected: (value) => update(() => index = value),
                onQuickActions: () => quickActions++,
                badges: const NavBadgeState(friendsRequests: 2),
                child: Center(child: Text('Page $index')),
              );
            }),
          );
      await tester.pumpWidget(shell());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(
          tester.widget<NavigationRail>(find.byType(NavigationRail)).extended,
          isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(
          tester.widget<NavigationRail>(find.byType(NavigationRail)).extended,
          isTrue);
      expect(find.byType(MainScreenNavBar), findsNothing);
      await tester.tap(find.text('Friends'));
      await tester.pumpAndSettle();
      expect(find.text('Page 1'), findsOneWidget);
      expect(
          tester
              .widget<NavigationRail>(find.byType(NavigationRail))
              .selectedIndex,
          1);
      final expandedWidth =
          tester.getSize(find.byType(MainScreenNavRail)).width;
      await tester.tap(find.byTooltip('Collapse sidebar'));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(MainScreenNavRail)).width,
          lessThan(expandedWidth));
      expect(find.byTooltip('Expand sidebar'), findsOneWidget);
      expect(find.byType(Badge), findsWidgets);
      await tester.tap(find.byTooltip('Quick actions'));
      await tester.pumpAndSettle();
      expect(quickActions, 1);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(shell());
      expect(
          tester.widget<NavigationRail>(find.byType(NavigationRail)).extended,
          isFalse);
      await tester.tap(find.byTooltip('Expand sidebar'));
      await tester.pumpAndSettle();
      expect(
          tester.widget<NavigationRail>(find.byType(NavigationRail)).extended,
          isTrue);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('page gets available width and survives navigation resizing',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 720);
    addTearDown(tester.view.reset);
    final field = TextEditingController(text: 'Draft stays');
    addTearDown(field.dispose);
    double contentWidth = 0;
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(platform: TargetPlatform.windows),
      home: MainScreenNavigation(
        storage: storage,
        selectedIndex: 0,
        onTabSelected: (_) {},
        onQuickActions: () {},
        badges: const NavBadgeState(),
        child: Builder(builder: (context) {
          contentWidth = MediaQuery.sizeOf(context).width;
          return TextField(controller: field);
        }),
      ),
    ));
    expect(contentWidth, lessThan(1280));
    final fieldElement = tester.element(find.byType(TextField));
    await tester.tap(find.byTooltip('Collapse sidebar'));
    await tester.pumpAndSettle();
    expect(contentWidth, greaterThan(1100));
    for (final size in [
      const Size(700, 520),
      const Size(480, 400),
      const Size(1280, 720)
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      expect(find.text('Draft stays'), findsOneWidget);
      expect(tester.element(find.byType(TextField)), same(fieldElement));
      expect(tester.takeException(), isNull);
    }
  });
}
