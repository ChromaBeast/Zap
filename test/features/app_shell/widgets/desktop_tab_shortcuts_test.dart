import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/app_shell/widgets/desktop_tab_shortcuts.dart';

Future<List<int>> _press(
  WidgetTester tester,
  TargetPlatform platform,
  LogicalKeyboardKey modifier,
) async {
  debugDefaultTargetPlatformOverride = platform;
  final selected = <int>[];
  await tester.pumpWidget(MaterialApp(
    home: DesktopTabShortcuts(
      onTabSelected: selected.add,
      child: const SizedBox.expand(),
    ),
  ));
  await tester.sendKeyDownEvent(modifier);
  await tester.sendKeyEvent(LogicalKeyboardKey.digit2);
  await tester.sendKeyUpEvent(modifier);
  debugDefaultTargetPlatformOverride = null;
  return selected;
}

void main() {
  testWidgets('Cmd+2 selects the second tab on macOS', (tester) async {
    expect(await _press(tester, TargetPlatform.macOS, LogicalKeyboardKey.meta),
        [1]);
  });

  testWidgets('Ctrl+2 selects the second tab on Windows', (tester) async {
    expect(
        await _press(
            tester, TargetPlatform.windows, LogicalKeyboardKey.control),
        [1]);
  });

  testWidgets('shortcuts are inactive on phones', (tester) async {
    expect(
        await _press(
            tester, TargetPlatform.android, LogicalKeyboardKey.control),
        isEmpty);
  });
}
