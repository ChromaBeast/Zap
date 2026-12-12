import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/features/friends/models/friend_discovery_models.dart';
import 'package:zap/features/friends/screens/add_friend_screen.dart';
import 'package:zap/shared/state/zap.dart';

void main() {
  tearDown(() async => Zap.reset());

  const ana = FriendSearchResult(
    kind: FriendSearchKind.found,
    email: 'ana@x.co',
    userId: 'u1',
    displayName: 'Ana',
    canRequest: true,
    lookupToken: 't',
  );

  Future<Future<bool>> open(WidgetTester tester, String? uid) async {
    late Future<bool> result;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () =>
              result = confirmAddPerson(context, ana, expectedUid: uid),
          child: const Text('go'),
        ),
      ),
    ));
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('asks "Add Ana?" and sends only after confirmation',
      (tester) async {
    final result = await open(tester, 'u1');
    expect(find.text('Add Ana?'), findsOneWidget);
    await tester.tap(find.text('Send request'));
    await tester.pumpAndSettle();
    expect(await result, isTrue);
  });

  testWidgets('cancel never sends', (tester) async {
    final result = await open(tester, null);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await result, isFalse);
  });
}
