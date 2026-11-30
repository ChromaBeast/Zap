import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/app_shell/widgets/desktop_drop_target.dart';

Widget _app() => MaterialApp(
      home: DesktopDropTarget(
        onPaths: (_) {},
        label: 'Drop files to send',
        child: const Text('content'),
      ),
    );

void main() {
  testWidgets('is a pass-through on phones', (tester) async {
    await tester.pumpWidget(_app());
    expect(find.byType(DropTarget), findsNothing);
    expect(find.text('content'), findsOneWidget);
  });

  testWidgets('wraps content in a drop target on desktop', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    await tester.pumpWidget(_app());
    expect(find.byType(DropTarget), findsOneWidget);
    expect(find.text('content'), findsOneWidget);
    expect(find.text('Drop files to send'), findsNothing);
    debugDefaultTargetPlatformOverride = null;
  });
}
