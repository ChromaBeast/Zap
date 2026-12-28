import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/targets/send_target_preferences_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';
import 'package:zap/features/transfers/shared/widgets/sections/device_picker_card.dart';
import 'package:zap/features/transfers/shared/widgets/sections/device_picker_section.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/zap.dart';
import '../../../../shared/get_storage_test_support.dart';

part 'device_picker_section_test_fakes.dart';

void main() {
  late _Devices devices;
  late _Friends friends;
  late _Nearby nearby;
  late _Native native;
  late _Workflow workflow;
  setUp(() async {
    await Zap.reset();
    Zap.testMode = true;
    Zap.put<AuthService>(_Auth());
    devices = Zap.put<DeviceService>(_Devices()) as _Devices;
    friends = Zap.put<FriendsService>(_Friends()) as _Friends;
    nearby = Zap.put<OfflineNearbyService>(_Nearby()) as _Nearby;
    native = Zap.put<NearbyNativeTransportService>(_Native()) as _Native;
    workflow = Zap.put<RemoteShareWorkflow>(_Workflow()) as _Workflow;
    Zap.put(SendTargetPreferencesService(
        storage: await initTestStorage('device_picker_section')));
  });
  tearDown(Zap.reset);

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(const MaterialApp(
        home:
            Scaffold(body: SingleChildScrollView(child: DevicePickerSection())),
      ));

  testWidgets('no recipients shows neither the list nor See all',
      (tester) async {
    await pump(tester);
    expect(find.text('Send to'), findsNothing);
    expect(find.text('See all'), findsNothing);
  });

  testWidgets('exactly four recipients are all listed without See all',
      (tester) async {
    nearby.nearbyPeers.assignAll([_peer('n1', 'Nearby 1')]);
    devices.myDevices.assignAll([_device('d1', 'Device 1')]);
    friends.friends
        .assignAll([_friend('f1', 'Friend 1'), _friend('f2', 'Friend 2')]);
    await pump(tester);
    for (final name in ['Nearby 1', 'Device 1', 'Friend 1', 'Friend 2']) {
      expect(find.text(name), findsOneWidget);
    }
    expect(find.text('See all'), findsNothing);
  });

  List<String> shownNames(WidgetTester tester) => tester
      .widgetList<CircularTargetCard>(find.byType(CircularTargetCard))
      .map((card) => card.target.name)
      .toList();

  testWidgets('more than four lists four and See all opens the Send sheet',
      (tester) async {
    nearby.nearbyPeers
        .assignAll([_peer('n1', 'Nearby 1'), _peer('n2', 'Nearby 2')]);
    devices.myDevices.assignAll([_device('d1', 'Device 1')]);
    friends.friends.assignAll([
      _friend('f1', 'Friend 1'),
      _friend('f2', 'Friend 2'),
      _friend('f3', 'Friend 3'),
    ]);
    await pump(tester);
    expect(
        shownNames(tester), ['Nearby 1', 'Nearby 2', 'Device 1', 'Friend 1']);
    await tester.tap(find.text('See all'));
    await tester.pump();
    expect(workflow.sendFlows, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('recent recipients lead, then online, then offline',
      (tester) async {
    final fran = _friend('fran', 'Fran', online: false);
    nearby.nearbyPeers.assignAll([_peer('n1', 'Nearby 1')]);
    devices.myDevices.assignAll([_device('off', 'Old tablet', online: false)]);
    friends.friends.assignAll([
      _friend('otto', 'Otto', online: false),
      fran,
      _friend('olly', 'Olly'),
      _friend('ola', 'Ola'),
    ]);
    Zap.find<SendTargetPreferencesService>().markFriendUsed(fran);
    await pump(tester);
    // Fran was used last, so leads though offline; Old tablet and Otto are
    // offline and wait behind See all.
    expect(shownNames(tester), ['Fran', 'Nearby 1', 'Ola', 'Olly']);
    expect(find.text('See all'), findsOneWidget);
  });

  for (final brightness in Brightness.values) {
    testWidgets('list with See all renders in ${brightness.name} theme',
        (tester) async {
      nearby.nearbyPeers
          .assignAll([for (var i = 1; i <= 3; i++) _peer('n$i', 'Nearby $i')]);
      friends.friends.assignAll(
          [for (var i = 1; i <= 3; i++) _friend('f$i', 'Friend $i')]);
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData(brightness: brightness),
        home: const Scaffold(
            body: SingleChildScrollView(child: DevicePickerSection())),
      ));
      expect(find.byType(CircularTargetCard), findsNWidgets(4));
      // One grouped card: rows are flat and separated by 3 dividers.
      expect(
          tester
              .widgetList<CircularTargetCard>(find.byType(CircularTargetCard))
              .every((card) => card.grouped),
          isTrue);
      expect(find.byType(Divider), findsNWidgets(3));
      expect(find.text('See all'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  group('offline own devices fold', () {
    const showTwo = 'Show 2 offline devices';
    const hide = 'Hide offline devices';

    testWidgets('no offline devices shows no fold line', (tester) async {
      devices.myDevices.assignAll([_device('d1', 'Laptop')]);
      friends.friends.assignAll([_friend('f1', 'Friend 1', online: false)]);
      await pump(tester);
      expect(shownNames(tester), ['Laptop', 'Friend 1']);
      expect(find.textContaining('offline device'), findsNothing);
    });

    testWidgets('offline devices fold; offline friends stay listed',
        (tester) async {
      devices.myDevices.assignAll([
        _device('d1', 'Laptop'),
        _device('old1', 'Old tablet', online: false),
        _device('old2', 'Old PC', online: false),
      ]);
      friends.friends.assignAll([_friend('f1', 'Fran', online: false)]);
      await pump(tester);
      expect(shownNames(tester), ['Laptop', 'Fran']);
      expect(find.text(showTwo), findsOneWidget);
      expect(find.text('See all'), findsNothing);

      await tester.tap(find.text(showTwo));
      await tester.pump();
      expect(shownNames(tester).take(2), ['Laptop', 'Fran']);
      expect(shownNames(tester).skip(2),
          unorderedEquals(['Old tablet', 'Old PC']));
      expect(find.text(hide), findsOneWidget);
      await tester.tap(find.text('Old PC'));
      expect(workflow.sentDevices, ['old2']);

      await tester.tap(find.text(hide));
      await tester.pump();
      expect(shownNames(tester), ['Laptop', 'Fran']);
      expect(find.text(showTwo), findsOneWidget);
    });

    testWidgets('only offline devices are listed without a fold',
        (tester) async {
      devices.myDevices.assignAll([
        _device('old1', 'Old tablet', online: false),
        _device('old2', 'Old PC', online: false),
      ]);
      await pump(tester);
      expect(shownNames(tester), unorderedEquals(['Old tablet', 'Old PC']));
      expect(find.textContaining('offline device'), findsNothing);
    });

    testWidgets('fold does not count toward the four and leaves See all alone',
        (tester) async {
      devices.myDevices.assignAll([
        for (var i = 1; i <= 3; i++) _device('d$i', 'Device $i'),
        _device('old', 'Old tablet', online: false),
      ]);
      friends.friends.assignAll([_friend('f1', 'Friend 1')]);
      await pump(tester);
      // Four online recipients fill Home; the fold sits under them.
      expect(shownNames(tester),
          unorderedEquals(['Device 1', 'Device 2', 'Device 3', 'Friend 1']));
      expect(find.text('See all'), findsNothing);
      expect(find.text('Show 1 offline device'), findsOneWidget);

      // A fifth online recipient brings See all; offline devices then wait
      // in the Send sheet instead of below the recipients Home leaves out.
      friends.friends.add(_friend('f2', 'Friend 2'));
      await tester.pump();
      expect(shownNames(tester),
          unorderedEquals(['Device 1', 'Device 2', 'Device 3', 'Friend 1']));
      expect(find.text('See all'), findsOneWidget);
      expect(find.textContaining('offline device'), findsNothing);
    });

    for (final brightness in Brightness.values) {
      testWidgets('expanded fold renders in ${brightness.name} theme',
          (tester) async {
        devices.myDevices.assignAll([
          _device('d1', 'Laptop'),
          _device('old1', 'Old tablet', online: false),
          _device('old2', 'Old PC', online: false),
        ]);
        await tester.pumpWidget(MaterialApp(
          theme: ThemeData(brightness: brightness),
          home: const Scaffold(
              body: SingleChildScrollView(child: DevicePickerSection())),
        ));
        await tester.tap(find.text(showTwo));
        await tester.pump();
        expect(find.byType(CircularTargetCard), findsNWidgets(3));
        expect(find.text(hide), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  testWidgets('a nearby peer never hides a friend or another peer',
      (tester) async {
    devices.myDevices.assignAll([
      _device('current', 'This phone'),
      _device('saved', 'Saved laptop', os: 'Windows')
    ]);
    nearby.nearbyPeers.assignAll([
      _peer('current', 'This phone'),
      _peer('saved', 'Saved discovered'),
      _peer('neighbor', 'Old neighbor'),
      _peer('friend-device', 'Ava nearby', uid: 'ava'),
    ]);
    native.nearbyPeers.assignAll([
      _peer('neighbor', 'Neighbor PC'),
      _peer('native', 'Nearby phone', address: '')
    ]);
    friends.friends.assignAll([_friend('ava', 'Ava'), _friend('bob', 'Bob')]);
    await pump(tester);
    expect(find.text('This phone'), findsNothing);
    expect(find.text('Saved discovered'), findsNothing);
    // Wi-Fi and native peers that claim the same ids stay apart.
    expect(shownNames(tester),
        ['Old neighbor', 'Ava nearby', 'Neighbor PC', 'Nearby phone']);
    expect(find.text('On your Wi-Fi · Not verified'), findsNWidgets(3));
    expect(find.text('Nearby · Not verified'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    await tester.tap(find.text('Neighbor PC'));
    expect(workflow.sentNearby, ['neighbor']);

    // With fewer peers, Ava is listed beside the peer claiming to be Ava.
    native.nearbyPeers.clear();
    nearby.nearbyPeers
        .assignAll([_peer('friend-device', 'Ava nearby', uid: 'ava')]);
    await tester.pump();
    expect(shownNames(tester), ['Ava nearby', 'Saved laptop', 'Ava', 'Bob']);

    nearby.nearbyPeers.add(_peer('neighbor', 'Old neighbor'));
    await tester.pump();
    await tester.tap(find.text('See all'));
    expect(workflow.sendFlows, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('remote mode excludes nearby and restores friend recipients',
      (tester) async {
    workflow.sendMode.value = TransferSendMode.remote;
    nearby.nearbyPeers
        .assignAll([_peer('ava-device', 'Ava nearby', uid: 'ava')]);
    friends.friends.assignAll([_friend('ava', 'Ava')]);
    devices.myDevices.assignAll([_device('saved', 'Laptop')]);
    await pump(tester);
    expect(find.text('Ava nearby'), findsNothing);
    expect(find.text('Ava'), findsOneWidget);
    expect(find.textContaining(RegExp(r'^\d+$')), findsNothing);
    expect(find.text('Over the internet'), findsWidgets);
    await tester.tap(find.text('Ava'));
    await tester.pump();
    expect(workflow.friendSends, ['ava']);
    expect(workflow.pickCalls, 1);
  });

  testWidgets('cancelled file picking never sends a friend transfer',
      (tester) async {
    friends.friends.assignAll([_friend('bob', '', email: 'bob@example.com')]);
    workflow.pickResult = false;
    await pump(tester);
    expect(find.text('bob'), findsOneWidget);
    await tester.tap(find.text('bob'));
    await tester.pump();
    expect(workflow.pickCalls, 1);
    expect(workflow.friendSends, isEmpty);
  });

  testWidgets(
      'local mode ignores native peers and explains undiscovered devices',
      (tester) async {
    workflow.sendMode.value = TransferSendMode.local;
    native.nearbyPeers.assignAll([_peer('native', 'Native only')]);
    devices.sameNetwork = false;
    devices.myDevices.assignAll([
      _device('saved', 'Online phone'),
      _device('offline', 'Offline phone', online: false)
    ]);
    await pump(tester);
    expect(find.text('Native only'), findsNothing);
    expect(find.text('Not nearby'), findsOneWidget);
    // The offline phone is folded until asked for.
    expect(find.text('Offline'), findsNothing);
    await tester.tap(find.text('Show 1 offline device'));
    await tester.pump();
    expect(find.text('Offline'), findsOneWidget);
    await tester.tap(find.text('Internet'));
    await tester.pump();
    expect(workflow.sendMode.value, TransferSendMode.remote);
  });

  testWidgets(
      'empty mode includes discovery retry and hides absent dependencies',
      (tester) async {
    await pump(tester);
    expect(find.text('Send to'), findsNothing);
    workflow.sendMode.value = TransferSendMode.local;
    await tester.pump();
    await tester.pumpAndSettle();
    final retry = find.text('Search again');
    expect(retry, findsOneWidget);
    await tester.tap(retry);
    expect(nearby.retries, 1);
    await Zap.delete<RemoteShareWorkflow>();
    await tester.pumpWidget(const SizedBox());
    await pump(tester);
    expect(find.byType(DevicePickerSection), findsOneWidget);
    expect(find.text('Send to'), findsNothing);
  });
}

DeviceModel _device(String id, String name,
        {String os = 'Android', bool online = true}) =>
    DeviceModel(
        id: id, name: name, os: os, lastSeen: DateTime.now(), isOnline: online);
Friend _friend(String id, String name,
        {String email = 'friend@example.com', bool online = true}) =>
    Friend(
        id: id,
        userId: 'me',
        friendUserId: id,
        friendEmail: email,
        friendDisplayName: name,
        addedAt: DateTime(2026),
        isOnline: online);
LocalNearbyPeer _peer(String id, String name,
        {String uid = 'other', String address = '192.168.1.20'}) =>
    LocalNearbyPeer(
        uid: uid,
        displayName: name,
        deviceId: id,
        publicKey: '',
        expiresAt: DateTime.now().add(const Duration(minutes: 1)),
        address: address,
        port: 4000,
        visibility: 'nearby');
