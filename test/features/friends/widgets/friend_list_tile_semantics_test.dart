import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/widgets/tiles/friend_list_tile.dart';

void main() {
  testWidgets('tile merges name, presence and favorite into one label',
      (tester) async {
    final handle = tester.ensureSemantics();
    final friend = Friend(
      id: 'f1',
      userId: 'u1',
      friendUserId: 'f1-uid',
      friendEmail: 'a@example.com',
      friendDisplayName: 'Ada',
      addedAt: DateTime(2024),
      isOnline: true,
      isFavorite: true,
    );
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: FriendListTile(friend: friend, onTap: () {})),
    ));

    expect(find.bySemanticsLabel('Ada, Online, Favorite'), findsOneWidget);
    // The overflow menu stays a separate, reachable control.
    expect(find.byType(PopupMenuButton<String>), findsOneWidget);
    handle.dispose();
  });

  testWidgets('an offline section row announces the email it shows',
      (tester) async {
    final handle = tester.ensureSemantics();
    final friend = Friend(
      id: 'f1',
      userId: 'u1',
      friendUserId: 'f1-uid',
      friendEmail: 'a@example.com',
      friendDisplayName: 'Ada',
      addedAt: DateTime(2024),
    );
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
          body: FriendListTile(friend: friend, showOfflineStatus: false)),
    ));
    expect(find.bySemanticsLabel('Ada, Offline or hidden, a@example.com'),
        findsOneWidget);
    handle.dispose();
  });
}
