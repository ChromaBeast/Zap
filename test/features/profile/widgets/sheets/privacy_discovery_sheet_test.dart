import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/core/widgets/app_toggle.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/profile/widgets/sheets/privacy_discovery_sheet.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/state/zap.dart';

import '../../../../shared/get_storage_test_support.dart';
import '../../profile_test_support.dart';
import 'privacy_sheet_firebase_fakes.dart';

void main() {
  late PrivacyFirestore firestore;
  late AppDatabase db;
  late ProfileHandles handles;
  setUp(() async {
    await Zap.reset();
    Zap.testMode = true;
    await initTestStorage('privacy_discovery_sheet');
    await GetStorage.init();
    await GetStorage().erase();
    firestore = PrivacyFirestore();
    firestore.documents['users/owner'] = {};
    db = privacyDatabase();
    handles = ProfileHandles();
    Zap.put<AuthService>(ProfileAuth());
    Zap.put<FriendsService>(PrivacyFriends(firestore, db));
  });
  tearDown(() async {
    await Zap.reset();
    await db.close();
    await GetStorage().save();
  });
  AppToggle toggle(WidgetTester tester, String label) =>
      tester.widget<AppToggle>(
          find.byWidgetPredicate((w) => w is AppToggle && w.label == label));

  testWidgets(
      'discovery controls save independent preferences and change username',
      (tester) async {
    await mountProfile(tester, PrivacyDiscoverySheet(handleService: handles));
    expect(find.text('@existing_handle'), findsOneWidget);
    expect(find.text('Nobody is blocked right now.'), findsOneWidget);
    await tapProfile(tester, 'Find me by username');
    expect(toggle(tester, 'Find me by username').value, isFalse);
    await tapProfile(tester, 'Hidden');
    expect(firestore.documents['users/owner']!['visibility'], 'hidden');
    await tapProfile(tester, 'Email search');
    expect(firestore.documents['users/owner']!['visibility'],
        'discoverable_by_exact_email');
    await tapProfile(tester, 'Accept new friend requests');
    expect(toggle(tester, 'Accept new friend requests').value, isFalse);
    await tapProfile(tester, 'Show my online status');
    expect(toggle(tester, 'Show my online status').value, isFalse);
    final data = firestore.documents['users/owner']!;
    expect((
      data['handleSearchEnabled'],
      data['acceptsInvites'],
      data['shareOnlineStatus']
    ), (
      false,
      false,
      false
    ));
    expect(
        firestore.documents['users/owner/public/profile']!['shareOnlineStatus'],
        isFalse);
    await tapProfile(tester, 'Change');
    await tester.enterText(find.byType(TextFormField), 'changed_handle');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    await tapProfile(tester, 'Save');
    expect(find.text('@changed_handle'), findsOneWidget);
  });

  testWidgets('failed save keeps prior UI and releases controls for retry',
      (tester) async {
    handles.handle = null;
    await mountProfile(tester, PrivacyDiscoverySheet(handleService: handles));
    expect(find.text('No username set'), findsOneWidget);
    firestore.fail = true;
    await tapProfile(tester, 'Accept new friend requests');
    expect(toggle(tester, 'Accept new friend requests').value, isTrue);
    expect(toggle(tester, 'Accept new friend requests').onChanged, isNotNull);
    expect(firestore.committed, isEmpty);
    firestore.fail = false;
    await tapProfile(tester, 'Accept new friend requests');
    expect(toggle(tester, 'Accept new friend requests').value, isFalse);
  });

  testWidgets('one toggle writes one field, whatever this device had cached',
      (tester) async {
    GetStorage().writeInMemory('zap_discovery_prefs_owner', {
      'visibility': 'discoverable_by_exact_email',
      'acceptsInvites': true,
      'shareOnlineStatus': true,
      'handleSearchEnabled': true,
    });
    firestore.documents['users/owner'] = {
      'visibility': 'hidden',
      'shareOnlineStatus': false,
    };
    await mountProfile(tester, PrivacyDiscoverySheet(handleService: handles));
    expect(toggle(tester, 'Show my online status').value, isFalse);
    await tapProfile(tester, 'Accept new friend requests');
    expect(firestore.committed.first.keys,
        unorderedEquals(['acceptsInvites', 'updatedAt']));
    expect(firestore.documents['users/owner']!['visibility'], 'hidden');
  });

  testWidgets('a failed load offers a retry instead of public defaults',
      (tester) async {
    firestore.failReads = true;
    await mountProfile(tester, PrivacyDiscoverySheet(handleService: handles));
    expect(find.byType(AppToggle), findsNothing);
    firestore.failReads = false;
    await tapProfile(tester, 'Try again');
    expect(find.byType(AppToggle), findsWidgets);
  });

  testWidgets('an offline copy never unlocks the controls', (tester) async {
    firestore.offline = true;
    await mountProfile(tester, PrivacyDiscoverySheet(handleService: handles));
    expect(find.byType(AppToggle), findsNothing);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('pending discovery write disables all preference controls',
      (tester) async {
    await mountProfile(tester, PrivacyDiscoverySheet(handleService: handles));
    firestore.pending = Completer<void>();
    await tester.tap(find.text('Find me by username'));
    await tester.pump();
    expect(toggle(tester, 'Show my online status').onChanged, isNull);
    firestore.pending!.complete();
    await tester.pumpAndSettle();
    expect(toggle(tester, 'Show my online status').onChanged, isNotNull);
  });

  testWidgets(
      'blocked people remain on failure and disappear only after successful unblock',
      (tester) async {
    firestore.documents['users/owner/blockedUsers/blocked'] = {
      'targetUid': 'blocked',
      'displayName': 'Blocked person',
      'email': 'blocked@example.com',
    };
    await mountProfile(tester, PrivacyDiscoverySheet(handleService: handles));
    expect(find.text('Blocked person'), findsOneWidget);
    expect(find.text('blocked@example.com'), findsOneWidget);
    firestore.fail = true;
    await tapProfile(tester, 'Unblock');
    expect(find.text('Blocked person'), findsOneWidget);
    expect(firestore.deletes, isEmpty);
    firestore.fail = false;
    await tapProfile(tester, 'Unblock');
    expect(firestore.deletes, ['users/owner/blockedUsers/blocked']);
    expect(find.text('Nobody is blocked right now.'), findsOneWidget);
    expect(find.text('Blocked person'), findsNothing);
  });

  for (final entry in {
    'light': AppTheme.lightTheme,
    'dark': AppTheme.darkTheme,
  }.entries) {
    testWidgets(
        'sheet keeps every control under one summary line '
        '(${entry.key} theme)', (tester) async {
      tester.view.physicalSize = const Size(900, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        theme: entry.value,
        home: Scaffold(body: PrivacyDiscoverySheet(handleService: handles)),
      ));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
          find.text(
              'Choose who can find you, send you requests and see you online.'),
          findsOneWidget);
      for (final control in [
        'Change',
        'Find me by username',
        'Email search',
        'Hidden',
        'Accept new friend requests',
        'Show my online status',
        'Blocked people',
      ]) {
        expect(find.text(control), findsOneWidget, reason: control);
      }
      for (final sentence in [
        'Turn this off to stop new Find People and QR requests.',
        'Turn this off to appear offline to friends while you use Zap.',
        'Your profile will not appear in Find People email search.',
      ]) {
        expect(find.text(sentence), findsNothing, reason: sentence);
      }
      for (final toggle
          in tester.widgetList<AppToggle>(find.byType(AppToggle))) {
        expect(toggle.subtitle, isNull, reason: toggle.label);
      }
    });
  }
}
