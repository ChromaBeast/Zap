import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

void main() {
  group('responsive layout helpers', () {
    test('classifies width buckets for phones, foldables, and tablets', () {
      expect(appWidthSizeFor(420), AppWidthSize.compact);
      expect(appWidthSizeFor(760), AppWidthSize.medium);
      expect(appWidthSizeFor(1280), AppWidthSize.expanded);
    });

    test('enables split content only for wider layouts', () {
      expect(appUsesTwoPaneLayout(979), isFalse);
      expect(appUsesTwoPaneLayout(980), isTrue);
    });

    test('keeps target grids at four columns on phones', () {
      expect(appTargetGridColumns(390), 4);
      expect(appTargetGridColumns(560), 4);
    });

    test('expands target grids on foldables and tablets', () {
      expect(appTargetGridColumns(760), 5);
      expect(appTargetGridColumns(1280), 6);
    });

    test('caps content width on larger devices', () {
      expect(appContentMaxWidthFor(480), 480);
      expect(appContentMaxWidthFor(800), 840);
      expect(appContentMaxWidthFor(1440), 1180);
    });
  });

  group('sheet layout helpers', () {
    test('named breakpoints back the width buckets', () {
      expect(appCompactWidth, 700.0);
      expect(appSplitWidth, 980.0);
      expect(appExpandedWidth, 1100.0);
      expect(appWidthSizeFor(appCompactWidth), AppWidthSize.medium);
      expect(appUsesTwoPaneLayout(appSplitWidth), isTrue);
      expect(appWidthSizeFor(appExpandedWidth), AppWidthSize.expanded);
    });

    testWidgets('caps sheet width and centers content on wide windows',
        (tester) async {
      late BuildContext captured;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                captured = context;
                return ConstrainedSheetChild(
                  child:
                      Container(key: const Key('wide-child'), height: 24),
                );
              },
            ),
          ),
        ),
      );

      expect(appSheetMaxWidth(captured), 560);

      final box =
          tester.renderObject<RenderBox>(find.byKey(const Key('wide-child')));
      expect(box.size.width, 560 - appHorizontalPaddingFor(800) * 2);
      expect(box.localToGlobal(Offset.zero).dx,
          (800 - (560 - appHorizontalPaddingFor(800) * 2)) / 2);
    });

    testWidgets('keeps sheet content full width on compact windows',
        (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ConstrainedSheetChild(
              child: Container(key: const Key('compact-child'), height: 24),
            ),
          ),
        ),
      );

      final box = tester.renderObject<RenderBox>(
          find.byKey(const Key('compact-child')));
      expect(box.size.width, 400 - appHorizontalPaddingFor(400) * 2);
      expect(box.localToGlobal(Offset.zero).dx, appHorizontalPaddingFor(400));
    });
  });
}
