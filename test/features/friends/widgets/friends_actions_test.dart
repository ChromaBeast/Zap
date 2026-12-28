import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/models/friend_request_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/friends/widgets/tabs/friends_tab.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/friends/screens/friends_screen.dart';
import 'package:zap/features/friends/widgets/find_people/find_people_panel.dart';
import 'package:zap/features/friends/widgets/requests/incoming_requests.dart';
import 'package:zap/features/friends/widgets/tiles/outgoing_request_tile.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/database/database.dart';
import '../../profile/widgets/sheets/privacy_sheet_firebase_fakes.dart';
import '../../transfers/shared/services/transfer/requests/transfer_request_lifecycle_fakes.dart';

void main() {
  late PrivacyFriends service;
  late PrivacyFirestore firestore;
  late AppDatabase database;
  late RequestFunctions functions;
  late FriendsFeatureState controller;
  setUp(() async {
    await Zap.reset();
    Zap.testMode = true;
    firestore = PrivacyFirestore();
    database = privacyDatabase();
    functions = RequestFunctions();
    service = PrivacyFriends(firestore, database, functions: functions);
    Zap.put<FriendsService>(service);
    controller = Zap.put<FriendsFeatureState>(_Controller());
  });
  tearDown(() async {
    await Zap.reset();
    await database.close();
  });
  Future<void> pump(WidgetTester tester, Widget child) =>
      tester.pumpWidget(ProviderScope(
        overrides: [historyStateProvider.overrideWithValue(_FakeHistory())],
        child: MaterialApp(
            navigatorKey: appRootNavigatorKey, home: Scaffold(body: child)),
      ));

  Future<void> pumpSized(WidgetTester tester, double width, Widget child,
      {ThemeData? theme}) {
    tester.view.physicalSize = Size(width, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    return tester.pumpWidget(ProviderScope(
      overrides: [historyStateProvider.overrideWithValue(_FakeHistory())],
      child: MaterialApp(
          theme: theme, navigatorKey: appRootNavigatorKey, home: child),
    ));
  }

  for (final (name, theme) in [
    ('light', AppTheme.lightTheme),
    ('dark', AppTheme.darkTheme),
  ]) {
    for (final width in [390.0, 1000.0]) {
      testWidgets('friends at $width in $name: one list, no tabs or subtitle',
          (tester) async {
        service.friends.assignAll([_friend('Ava', online: true)]);
        service.outgoingRequests.add(_request('out', toName: 'Bob'));
        await pumpSized(tester, width, const FriendsScreen(), theme: theme);
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text('Friends'), findsWidgets);
        expect(find.text('Ava'), findsWidgets);
        expect(find.byType(TabBar), findsNothing);
        expect(find.text('Manage your connections and requests'), findsNothing);
        expect(find.textContaining('friend request'), findsNothing);
        // Sent requests live in Find people, not on the Friends list.
        expect(find.text('Bob'), findsNothing);
      });

      testWidgets('requests banner at $width in $name opens accept and decline',
          (tester) async {
        service.friends.assignAll([_friend('Zulu')]);
        service.incomingRequests
            .addAll([_request('incoming'), _request('second', from: 'Cy')]);
        await pumpSized(tester, width, const FriendsScreen(), theme: theme);
        await tester.pump();
        expect(find.text('2 friend requests'), findsOneWidget);
        await tester.tap(find.text('2 friend requests'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Friend requests'), findsOneWidget);
        expect(find.text('Ava'), findsOneWidget);
        expect(find.text('Cy'), findsOneWidget);
        await tester.tap(find.text('Accept').first);
        await tester.pump();
        expect(functions.calls.single.name, 'AcceptFriendRequest');
        expect(functions.calls.single.payload['requesterUid'], 'incoming');
        await tester.tap(find.byTooltip('Decline').first);
        await tester.pump();
        expect(firestore.deletes, isNotEmpty);
        service.incomingRequests.removeAt(0);
        await tester.pumpAndSettle();
        expect(find.text('1 friend request'), findsOneWidget);
      });
    }

    testWidgets('find people in $name lists sent requests with cancel',
        (tester) async {
      service.outgoingRequests.add(_request('outgoing', toName: 'Bob'));
      await pumpSized(
          tester, 390, Scaffold(body: FindPeoplePanel(controller: controller)),
          theme: theme);
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('SENT · 1'), findsOneWidget);
      expect(find.text('Bob'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
      expect(find.text('Search by handle or email'), findsWidgets);
      final deletes = firestore.deletes.length;
      await tester.tap(find.byTooltip('Cancel'));
      await tester.pump();
      expect(firestore.deletes.length, greaterThan(deletes));
      service.outgoingRequests.clear();
      await tester.pump();
      expect(find.text('SENT · 1'), findsNothing);
      expect(find.text('Search by handle or email'), findsWidgets);
    });
  }

  testWidgets('requests banner is a screen-reader button that opens requests',
      (tester) async {
    final semantics = tester.ensureSemantics();
    service.incomingRequests
        .addAll([_request('incoming'), _request('second', from: 'Cy')]);
    await pumpSized(tester, 390, const FriendsScreen());
    await tester.pump();
    final banner = find.bySemanticsLabel('2 friend requests');
    expect(banner, findsOneWidget);
    expect(
        tester.getSemantics(banner),
        matchesSemantics(
            label: '2 friend requests', isButton: true, hasTapAction: true));
    tester.semantics.tap(find.semantics.byLabel('2 friend requests'));
    await tester.pumpAndSettle();
    expect(find.text('Friend requests'), findsOneWidget);
    expect(find.text('Cy'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('accept all confirms before accepting', (tester) async {
    service.incomingRequests.add(_request('incoming'));
    await pump(tester, IncomingRequestsList(controller: controller));
    await tester.tap(find.text('Accept all'));
    await tester.pumpAndSettle();
    expect(find.text('Accept all requests?'), findsOneWidget);
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(functions.calls.single.name, 'AcceptFriendRequest');
  });

  testWidgets('accept all leaves out a request that arrived after the tap',
      (tester) async {
    service.incomingRequests.add(_request('incoming'));
    await pump(tester, IncomingRequestsList(controller: controller));
    await tester.tap(find.text('Accept all'));
    await tester.pumpAndSettle();
    service.incomingRequests.add(_request('late', from: 'Cy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(functions.calls.map((call) => call.payload['requesterUid']),
        ['incoming']);
  });

  testWidgets('accept all leaves out a request sent again meanwhile',
      (tester) async {
    final request = _request('incoming');
    service.incomingRequests.add(request);
    await pump(tester, IncomingRequestsList(controller: controller));
    await tester.tap(find.text('Accept all'));
    await tester.pumpAndSettle();
    service.incomingRequests
        .assignAll([request.copyWith(createdAt: DateTime(2027))]);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(functions.calls, isEmpty);
  });

  testWidgets('decline all does nothing when the dialog is cancelled',
      (tester) async {
    service.incomingRequests.add(_request('incoming'));
    await pump(tester, IncomingRequestsList(controller: controller));
    await tester.tap(find.text('Decline all'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel').last);
    await tester.pumpAndSettle();
    expect(firestore.deletes, isEmpty);
    expect(find.text('Ava'), findsOneWidget);
  });

  testWidgets('decline all declines every request once confirmed',
      (tester) async {
    service.incomingRequests
        .addAll([_request('incoming'), _request('second', from: 'Cy')]);
    await pump(tester, IncomingRequestsList(controller: controller));
    await tester.tap(find.text('Decline all'));
    await tester.pumpAndSettle();
    expect(find.text('Decline all requests?'), findsOneWidget);
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(firestore.deletes, [
      'users/me/incomingRequests/incoming',
      'users/incoming/outgoingRequests/me',
      'users/me/incomingRequests/second',
      'users/second/outgoingRequests/me',
    ]);
    expect(functions.calls, isEmpty);
    service.incomingRequests.clear();
    await tester.pumpAndSettle();
    expect(find.text('No pending requests'), findsOneWidget);
  });

  testWidgets(
      'outgoing request labels fall back to identifier, email and generic name',
      (tester) async {
    for (final label in ['@bob', 'bob@example.com', 'Zap user']) {
      var cancellations = 0;
      await pump(
          tester,
          OutgoingRequestTile(
              request: _request('out',
                  toIdentifier: label.startsWith('@') ? label : '',
                  toEmail: label.contains('@') && !label.startsWith('@')
                      ? label
                      : ''),
              onCancel: () => cancellations++));
      expect(find.text(label), findsOneWidget);
      await tester.tap(find.byTooltip('Cancel'));
      expect(cancellations, 1);
    }
  });

  for (final width in [390.0, 1000.0]) {
    testWidgets(
        'friends at $width sort favorites and search before showing detail actions',
        (tester) async {
      tester.view.physicalSize = Size(width, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      service.friends.assignAll([
        _friend('Zulu', online: false),
        _friend('Ava', online: true),
        _friend('Bob', online: true, favorite: true)
      ]);
      await pump(tester, FriendsTab(controller: controller));
      expect(tester.getTopLeft(find.text('Bob')).dy,
          lessThanOrEqualTo(tester.getTopLeft(find.text('Ava')).dy));
      await tester.enterText(find.byType(TextField), 'zulu');
      await tester.pumpAndSettle();
      expect(controller.listQuery.value, 'zulu');
      expect(find.text('Ava'), findsNothing);
      expect(find.text('Zulu'), findsOneWidget);
      await tester.tap(find.text('Zulu'));
      await tester.pumpAndSettle();
      expect(find.text('Friend details'), findsOneWidget);
      expect(find.text('Offline'), findsWidgets);
      await tester.tap(find.text('Mark favorite'));
      await tester.pumpAndSettle();
      expect(firestore.documents['users/owner/friends/Zulu']!['isFavorite'],
          isTrue);
      await tester.ensureVisible(find.text('Remove friend'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove friend'));
      await tester.pumpAndSettle();
      expect(
          find.text('Are you sure you want to remove Zulu?'), findsOneWidget);
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pumpAndSettle();
      expect(functions.calls.single.name, 'RemoveFriend');
      expect(functions.calls.single.payload['friendUid'], 'Zulu');
    });
  }
}

FriendRequest _request(String id,
        {String from = 'Ava',
        String toName = '',
        String toIdentifier = '',
        String toEmail = ''}) =>
    FriendRequest(
        id: id,
        fromUserId: id,
        fromEmail: '${from.toLowerCase()}@example.com',
        fromDisplayName: from,
        toUserId: 'me',
        createdAt: DateTime(2026),
        toDisplayName: toName,
        toIdentifier: toIdentifier,
        toEmail: toEmail);
Friend _friend(String name, {bool online = false, bool favorite = false}) =>
    Friend(
        id: name,
        userId: 'me',
        friendUserId: name,
        friendEmail: '$name@example.com',
        friendDisplayName: name,
        addedAt: DateTime(2026),
        isOnline: online,
        isFavorite: favorite);

class _Controller extends FriendsFeatureState {
  @override
  void onInit() {}
  @override
  void onClose() => emailController.dispose();
}

/// The friend sheet reads the history for its totals; none are needed here.
class _FakeHistory extends Fake implements HistoryFeatureState {
  @override
  final history = <TransferHistoryTableData>[].signal;
}
