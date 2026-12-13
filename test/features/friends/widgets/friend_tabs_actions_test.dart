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
import 'package:zap/features/friends/widgets/tabs/requests_tab.dart';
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

  for (final width in [390.0, 1000.0]) {
    testWidgets(
        'request cards at $width accept, decline, cancel and bulk-confirm',
        (tester) async {
      tester.view.physicalSize = Size(width, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      service.incomingRequests.add(_request('incoming'));
      service.outgoingRequests.add(_request('outgoing', toName: 'Bob'));
      await pump(tester, RequestsTab(controller: controller));
      expect(find.text('RECEIVED · 1'), findsOneWidget);
      expect(find.text('SENT · 1'), findsOneWidget);
      expect(find.text('Ava'), findsOneWidget);
      expect(find.text('Bob'), findsOneWidget);
      await tester.tap(find.text('Accept'));
      await tester.pump();
      await tester.tap(find.byTooltip('Decline'));
      await tester.pump();
      await tester.tap(find.byTooltip('Cancel'));
      await tester.pump();
      expect(functions.calls.single.name, 'AcceptFriendRequest');
      expect(functions.calls.single.payload['requesterUid'], 'incoming');
      expect(firestore.deletes, hasLength(4));
      await tester.tap(find.text('Accept all'));
      await tester.pumpAndSettle();
      expect(find.text('Accept all requests?'), findsOneWidget);
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(functions.calls, hasLength(2));
      await tester.tap(find.text('Decline all'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();
      expect(firestore.deletes, hasLength(4));
      service.incomingRequests.clear();
      service.outgoingRequests.clear();
      await tester.pumpAndSettle();
      expect(find.text('No pending requests'), findsOneWidget);
    });
  }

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
        {String toName = '', String toIdentifier = '', String toEmail = ''}) =>
    FriendRequest(
        id: id,
        fromUserId: id,
        fromEmail: 'ava@example.com',
        fromDisplayName: 'Ava',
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
