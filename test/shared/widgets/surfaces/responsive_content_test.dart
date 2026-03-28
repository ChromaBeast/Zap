import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/shared/widgets/surfaces/responsive_content.dart';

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
}
