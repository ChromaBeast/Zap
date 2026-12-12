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

  testWidgets('merges LAN/native peers and removes own or saved devices',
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
    expect(find.text('Old neighbor'), findsNothing);
    expect(find.text('Neighbor PC'), findsOneWidget);
    expect(find.text('Nearby phone'), findsOneWidget);
    expect(find.text('Ava'), findsNothing);
    expect(find.text('Bob'), findsOneWidget);
    // Nearby chip counts the neighbor, Ava's device and the native peer.
    expect(find.text('3'), findsOneWidget);
    await tester.tap(find.text('Neighbor PC'));
    await tester.tap(find.text('Saved laptop'));
    expect(workflow.sentNearby, ['neighbor']);
    expect(workflow.sentDevices, ['saved']);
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
    expect(find.textContaining('Friend · Over the internet'), findsWidgets);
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
    expect(find.textContaining('Not found nearby yet'),
        findsOneWidget);
    expect(find.textContaining('My device · Open Zap on this device'),
        findsOneWidget);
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
Friend _friend(String id, String name, {String email = 'friend@example.com'}) =>
    Friend(
        id: id,
        userId: 'me',
        friendUserId: id,
        friendEmail: email,
        friendDisplayName: name,
        addedAt: DateTime(2026),
        isOnline: true);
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
