import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/widgets/app_search_bar.dart';
import 'package:zap/core/widgets/app_text_field.dart';

void main() {
  Future<void> pumpIn(
    WidgetTester tester,
    TextDirection direction,
    Widget child,
  ) =>
      tester.pumpWidget(MaterialApp(
        home: Directionality(
          textDirection: direction,
          child:
              Scaffold(body: Center(child: SizedBox(width: 320, child: child))),
        ),
      ));

  for (final direction in TextDirection.values) {
    final rtl = direction == TextDirection.rtl;

    testWidgets('search icon sits at the reading start in ${direction.name}',
        (tester) async {
      await pumpIn(tester, direction, const AppSearchBar());
      final icon = tester.getCenter(find.byIcon(LucideIcons.search));
      final bar = tester.getCenter(find.byType(AppSearchBar));
      expect(rtl ? icon.dx > bar.dx : icon.dx < bar.dx, isTrue);
    });

    testWidgets(
        'text field prefix sits at the reading start in ${direction.name}',
        (tester) async {
      await pumpIn(
        tester,
        direction,
        const AppTextField(label: 'Email', prefixIcon: Icon(LucideIcons.mail)),
      );
      final icon = tester.getRect(find.byIcon(LucideIcons.mail));
      final field = tester.getRect(find.byType(TextField));
      // The prefix keeps its 16 px inset from the reading edge in both cases.
      final inset = rtl ? field.right - icon.right : icon.left - field.left;
      expect(inset, closeTo(16, 1));
    });
  }
}
