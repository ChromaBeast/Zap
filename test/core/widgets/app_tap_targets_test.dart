import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/core/widgets/app_button.dart';
import 'package:zap/core/widgets/app_icon_button.dart';

Future<void> _pump(WidgetTester tester, Widget child) {
  return tester.pumpWidget(MaterialApp(
    home: Scaffold(body: Center(child: child)),
  ));
}

void main() {
  testWidgets('a small icon button still has a 48dp tap area', (tester) async {
    var taps = 0;
    await _pump(
      tester,
      AppIconButton(icon: LucideIcons.x, size: 36, onTap: () => taps++),
    );
    final area = tester.getRect(find.descendant(
      of: find.byType(AppIconButton),
      matching: find.byType(GestureDetector),
    ));
    expect(area.size, const Size(48, 48));

    // A tap just outside the 36px circle but inside the area still lands.
    await tester.tapAt(area.topLeft + const Offset(3, 3));
    expect(taps, 1);
  });

  testWidgets('a compact button keeps a 48dp tall tap area', (tester) async {
    var taps = 0;
    await _pump(
      tester,
      AppButton(label: 'Clear', size: AppButtonSize.sm, onTap: () => taps++),
    );
    final area = tester.getRect(find.byType(AppButton));
    expect(area.height, greaterThanOrEqualTo(48));

    await tester.tapAt(Offset(area.center.dx, area.top + 2));
    expect(taps, 1);
  });
}
