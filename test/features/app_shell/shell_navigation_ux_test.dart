import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/app_shell/models/nav_badge_state.dart';
import 'package:zap/features/app_shell/widgets/lazy_tab_stack.dart';
import 'package:zap/features/app_shell/widgets/main_screen_nav_bar.dart';
import 'package:zap/features/transfers/shared/widgets/text_share_composer.dart';

void main() {
  testWidgets('tabs build lazily and keep their state when revisited',
      (tester) async {
    var builds = 0;
    var index = 0;
    final field = TextEditingController();
    addTearDown(field.dispose);
    late StateSetter update;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(builder: (context, setState) {
          update = setState;
          return LazyTabStack(index: index, children: [
            TextField(controller: field),
            Builder(builder: (_) {
              builds++;
              return const Text('Second tab');
            }),
          ]);
        }),
      ),
    ));
    expect(builds, 0);
    await tester.enterText(find.byType(TextField), 'draft');
    final fieldElement = tester.element(find.byType(TextField));

    update(() => index = 1);
    await tester.pump();
    expect(builds, 1);
    expect(find.text('Second tab'), findsOneWidget);

    update(() => index = 0);
    await tester.pump();
    expect(tester.element(find.byType(TextField)), same(fieldElement));
    expect(find.text('draft'), findsOneWidget);
  });

  testWidgets('phone nav bar shows tab labels and a Share button',
      (tester) async {
    var selected = -1;
    var shares = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        bottomNavigationBar: MainScreenNavBar(
          selectedIndex: 0,
          onTabSelected: (value) => selected = value,
          onQuickActions: () => shares++,
          badges: const NavBadgeState(),
        ),
      ),
    ));
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Friends'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    await tester.tap(find.text('History'));
    expect(selected, 2);
    await tester.tap(find.byTooltip('Share'));
    expect(shares, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('composer pastes clipboard text and detects links',
      (tester) async {
    tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.getData') {
        return <String, dynamic>{'text': 'https://example.com/file'};
      }
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null));
    await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: TextShareComposer())));
    await tester.tap(find.byTooltip('Paste from clipboard'));
    await tester.pump();
    expect(find.text('https://example.com/file'), findsOneWidget);
    final segments = tester.widget<SegmentedButton<dynamic>>(
        find.byWidgetPredicate((widget) => widget is SegmentedButton));
    expect(segments.selected.single.toString(), contains('link'));
  });
}
