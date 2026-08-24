import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/core/widgets/app_file_card.dart';
import 'package:zap/core/widgets/app_transfer_card.dart';

void main() {
  group('AppTransferCard', () {
    Future<void> pumpCard(
      WidgetTester tester,
      AppTransferCard card, {
      ThemeData? theme,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(body: Center(child: SizedBox(width: 280, child: card))),
        ),
      );
      await tester.pumpAndSettle();
    }

    AppTransferCard card({
      bool isOngoing = false,
      double? progress,
      VoidCallback? onTap,
      String name = 'report.pdf',
    }) {
      return AppTransferCard(
        icon: Icons.description_outlined,
        iconColor: Colors.blue,
        iconBg: Colors.blue.withValues(alpha: 0.1),
        name: name,
        meta: '2 MB - Ava',
        isOngoing: isOngoing,
        progress: progress,
        badge: isOngoing ? 'Sending' : 'Done',
        onTap: onTap,
      );
    }

    testWidgets('completed variant shows badge and meta without progress',
        (tester) async {
      await pumpCard(tester, card());

      expect(find.text('report.pdf'), findsOneWidget);
      expect(find.text('2 MB - Ava'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets('ongoing variant exposes its progress value', (tester) async {
      await pumpCard(tester, card(isOngoing: true, progress: 0.4));

      expect(find.text('Sending'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) => w is LinearProgressIndicator && w.value == 0.4,
        ),
        findsOneWidget,
      );
    });

    testWidgets('onTap fires when the card is tapped', (tester) async {
      var taps = 0;
      await pumpCard(tester, card(onTap: () => taps += 1));

      await tester.tap(find.text('report.pdf'));
      await tester.pumpAndSettle();

      expect(taps, 1);
    });

    testWidgets('long names request one-line ellipsis', (tester) async {
      final longName = '${'n' * 60}.pdf';
      await pumpCard(tester, card(name: longName));

      final text = tester.widget<Text>(find.text(longName));
      expect(text.overflow, TextOverflow.ellipsis);
    });

    testWidgets('renders under light and dark tokens', (tester) async {
      await pumpCard(tester, card());
      expect(tester.takeException(), isNull);

      await pumpCard(tester, card(isOngoing: true), theme: ThemeData.dark());
      expect(tester.takeException(), isNull);
    });
  });

  group('AppFileCard', () {
    Future<void> pumpCard(
      WidgetTester tester,
      AppFileCard card, {
      ThemeData? theme,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 40),
                  SizedBox(width: 320, child: card),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    AppFileCard card({
      AppFileCardState state = AppFileCardState.idle,
      Widget? thumbnail,
      VoidCallback? onRemove,
    }) {
      return AppFileCard(
        name: 'photo.jpg',
        size: '2 MB',
        date: 'Apr 11',
        type: 'Image',
        state: state,
        thumbnail: thumbnail,
        onRemove: onRemove,
      );
    }

    testWidgets('idle card renders metas and the default glyph',
        (tester) async {
      await pumpCard(tester, card());

      expect(find.text('photo.jpg'), findsOneWidget);
      expect(find.text('2 MB'), findsOneWidget);
      expect(find.text('Apr 11'), findsOneWidget);
      expect(find.text('Image'), findsOneWidget);
      expect(find.byIcon(LucideIcons.file), findsOneWidget);
      expect(find.byType(IconButton), findsNothing);
    });

    testWidgets('remove button fires its callback', (tester) async {
      var removed = 0;
      await pumpCard(tester, card(onRemove: () => removed += 1));

      await tester.tap(find.byTooltip('Remove file'));
      await tester.pumpAndSettle();

      expect(removed, 1);
    });

    testWidgets('thumbnail replaces the fallback glyph', (tester) async {
      await pumpCard(tester, card(thumbnail: const Icon(Icons.ac_unit)));

      expect(find.byIcon(Icons.ac_unit), findsOneWidget);
      expect(find.byIcon(LucideIcons.file), findsNothing);
    });

    testWidgets('hover lifts the card and exiting restores it',
        (tester) async {
      await pumpCard(tester, card());
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);

      await gesture.moveTo(tester.getCenter(find.text('photo.jpg')));
      await tester.pumpAndSettle();

      var decoration =
          tester.widget<AnimatedContainer>(find.byType(AnimatedContainer))
              .decoration as BoxDecoration;
      expect(decoration.boxShadow?.first.blurRadius, 26);

      await gesture.moveTo(const Offset(400, 10));
      await tester.pumpAndSettle();

      decoration =
          tester.widget<AnimatedContainer>(find.byType(AnimatedContainer))
              .decoration as BoxDecoration;
      expect(decoration.boxShadow?.first.blurRadius, 12);
    });

    testWidgets('removed state animates the card out', (tester) async {
      await pumpCard(tester, card(state: AppFileCardState.removed));
      await tester.pump(const Duration(milliseconds: 950));

      final opacity = tester.widget<Opacity>(find.byType(Opacity)).opacity;
      expect(opacity, lessThan(0.02));
    });

    testWidgets('dragging and dropped variants render without exceptions',
        (tester) async {
      await pumpCard(tester, card(state: AppFileCardState.dragging));
      expect(tester.takeException(), isNull);
      expect(find.text('photo.jpg'), findsOneWidget);

      await pumpCard(tester, card(state: AppFileCardState.dropped));
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders under dark tokens with a long name',
        (tester) async {
      final longName = '${'f' * 80}.jpg';
      await pumpCard(
        tester,
        AppFileCard(name: longName, size: '1 KB'),
        theme: ThemeData.dark(),
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.widget<Text>(find.text(longName)).overflow,
        TextOverflow.ellipsis,
      );
    });
  });
}
