import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/widgets/tiles/friend_list_tile.dart';

void main() {
  group('FriendListTile Widget Tests', () {
    testWidgets('renders friend details and handles interactions',
        (WidgetTester tester) async {
      final friend = Friend(
        id: 'friend-1',
        userId: 'user-1',
        friendUserId: 'friend-1-uid',
        friendEmail: 'friend1@example.com',
        friendDisplayName: 'Test Friend',
        addedAt: DateTime.now(),
        isOnline: true,
      );

      var tapCalled = false;
      var removeCalled = false;
      var favoriteCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FriendListTile(
              friend: friend,
              onTap: () => tapCalled = true,
              onRemove: () => removeCalled = true,
              onToggleFavorite: () => favoriteCalled = true,
            ),
          ),
        ),
      );

      // Online friends show their name with the email as the handle line.
      expect(find.text('Test Friend'), findsOneWidget);
      expect(find.text('friend1@example.com'), findsOneWidget);

      // Two-letter initials (Figma Avatar).
      expect(find.text('TF'), findsOneWidget);

      // Tap on the tile
      await tester.tap(find.text('Test Friend'));
      await tester.pump();
      expect(tapCalled, isTrue);

      // Open the popup menu
      final popupMenuFinder = find.byType(PopupMenuButton<String>);
      expect(popupMenuFinder, findsOneWidget);
      await tester.tap(popupMenuFinder);
      await tester.pumpAndSettle();

      // Tap Favorite/Unfavorite
      await tester.tap(find.text('Favorite'));
      await tester.pumpAndSettle();
      expect(favoriteCalled, isTrue);

      // Open menu again and tap Remove
      await tester.tap(popupMenuFinder);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(removeCalled, isTrue);
    });

    for (final showStatus in [true, false]) {
      testWidgets('offline row ${showStatus ? 'shows' : 'omits'} its status',
          (tester) async {
        final friend = Friend(
          id: 'friend-2',
          userId: 'user-1',
          friendUserId: 'friend-2-uid',
          friendEmail: 'quiet@example.com',
          friendDisplayName: 'Quiet Friend',
          addedAt: DateTime.now(),
        );
        for (final theme in [ThemeData.light(), ThemeData.dark()]) {
          await tester.pumpWidget(MaterialApp(
            theme: theme,
            home: Scaffold(
              body:
                  FriendListTile(friend: friend, showOfflineStatus: showStatus),
            ),
          ));
          expect(find.text('Quiet Friend'), findsOneWidget);
          expect(find.text('Offline or hidden'),
              showStatus ? findsOneWidget : findsNothing);
          expect(find.text('quiet@example.com'),
              showStatus ? findsNothing : findsOneWidget);
        }
      });
    }
  });
}
