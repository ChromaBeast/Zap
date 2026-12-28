import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/remote_share/widgets/send_target_picker_sheet.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/targets/send_target_preferences_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/zap.dart';

import '../../../../shared/get_storage_test_support.dart';

class _Workflow extends Mock implements RemoteShareWorkflow {
  @override
  final selectedFiles = <ShareableFile>[].signal;
  @override
  final sendMode = TransferSendMode.auto.signal;
  @override
  final deviceService = _Devices();
}

class _Discovery extends Mock implements OfflineNearbyService {
  @override
  final nearbyPeers = <LocalNearbyPeer>[].signal;
}

class _Native extends Mock implements NearbyNativeTransportService {
  @override
  final nearbyPeers = <LocalNearbyPeer>[].signal;
}

class _Friends extends Mock implements FriendsService {
  @override
  final friends = <Friend>[].signal;
}

class _Auth extends Mock implements AuthService {}

class _Devices extends Mock implements DeviceService {
  @override
  final myDevices = <DeviceModel>[].signal;
  @override
  String? get currentDeviceId => 'this-device';
  @override
  bool isLikelySameLocalNetwork(DeviceModel? device) => false;
}

LocalNearbyPeer _peer(String deviceId, String name) => LocalNearbyPeer(
      uid: 'uid-$deviceId',
      displayName: name,
      deviceId: deviceId,
      publicKey: '',
      expiresAt: DateTime.now().add(const Duration(minutes: 1)),
      address: '192.168.1.2',
      port: 1234,
      visibility: 'nearby',
    );

void main() {
  late _Workflow workflow;
  late _Discovery discovery;
  late _Native native;
  late _Friends friends;

  setUp(() async {
    await Zap.reset();
    Zap.testMode = true;
    workflow = _Workflow();
    discovery = _Discovery();
    native = _Native();
    friends = _Friends();
  });
  tearDown(Zap.reset);

  Future<void> openSheet(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final storage =
        (await tester.runAsync(() => initTestStorage('picker_search')))!;
    final auth = _Auth();
    when(auth.currentUser).thenReturn(null);
    Zap.put<OfflineNearbyService>(discovery);
    Zap.put<NearbyNativeTransportService>(native);
    Zap.put<FriendsService>(friends);
    Zap.put<AuthService>(auth);
    Zap.put(SendTargetPreferencesService(storage: storage));
    await tester.pumpWidget(MaterialApp(
      navigatorKey: appRootNavigatorKey,
      home: const Scaffold(body: SizedBox()),
    ));
    showSendTargetPickerSheet(workflow, allowChangeFiles: false);
    await tester.pumpAndSettle();
  }

  testWidgets('a search with no matches says so and can be cleared',
      (tester) async {
    friends.friends.add(Friend(
      id: 'f',
      userId: 'owner',
      friendUserId: 'ava',
      friendEmail: 'ava@example.com',
      friendDisplayName: 'Ava',
      addedAt: DateTime.now(),
    ));
    await openSheet(tester);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No one matches "zzz"'), findsOneWidget);
    expect(find.text('Looking for devices…'), findsNothing);

    await tester.tap(find.text('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('Ava'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Internet mode with no one says so instead of "looking"',
      (tester) async {
    workflow.sendMode.value = TransferSendMode.remote;
    await openSheet(tester);
    expect(find.text('No one to send to yet'), findsOneWidget);
    expect(find.text('Looking for devices…'), findsNothing);
  });

  testWidgets('nearby list matches Home: native peers, no duplicates',
      (tester) async {
    workflow.deviceService.myDevices.add(DeviceModel(
      id: 'saved-laptop',
      name: 'Saved laptop',
      os: 'windows',
      lastSeen: DateTime.now(),
      isOnline: true,
    ));
    discovery.nearbyPeers.addAll([
      _peer('saved-laptop', 'Saved laptop'),
      _peer('this-device', 'This phone'),
    ]);
    native.nearbyPeers.add(_peer('native-only', 'Native tablet'));
    await openSheet(tester);

    expect(find.text('Native tablet'), findsOneWidget);
    expect(find.text('Saved laptop'), findsOneWidget);
    expect(find.text('This phone'), findsNothing);

    // Nearby mode leaves native discovery out, as Home does.
    workflow.sendMode.value = TransferSendMode.local;
    await tester.pumpAndSettle();
    expect(find.text('Native tablet'), findsNothing);
  });

  testWidgets('a nearby peer claiming a friend does not hide the friend',
      (tester) async {
    friends.friends.add(Friend(
      id: 'f',
      userId: 'owner',
      friendUserId: 'uid-fake',
      friendEmail: 'ava@example.com',
      friendDisplayName: 'Ava',
      addedAt: DateTime.now(),
    ));
    native.nearbyPeers.add(_peer('fake', 'Ava too'));
    await openSheet(tester);

    expect(find.text('Ava'), findsOneWidget);
    expect(find.text('Ava too'), findsOneWidget);
    expect(find.textContaining('Not verified'), findsOneWidget);
  });

  group('offline own devices', () {
    DeviceModel device(String id, String name, {required bool online}) =>
        DeviceModel(
          id: id,
          name: name,
          os: 'windows',
          lastSeen: DateTime.now(),
          isOnline: online,
        );

    testWidgets('fold under a line that expands and collapses them',
        (tester) async {
      workflow.deviceService.myDevices.addAll([
        device('on', 'Work laptop', online: true),
        device('off1', 'Old tablet', online: false),
        device('off2', 'Old PC', online: false),
      ]);
      friends.friends.add(Friend(
        id: 'f',
        userId: 'owner',
        friendUserId: 'ava',
        friendEmail: 'ava@example.com',
        friendDisplayName: 'Ava',
        addedAt: DateTime.now(),
        isOnline: false,
      ));
      await openSheet(tester);
      // Offline friends stay listed; offline devices fold.
      expect(find.text('Ava'), findsOneWidget);
      expect(find.text('Work laptop'), findsOneWidget);
      expect(find.text('Old tablet'), findsNothing);
      expect(find.text('Old PC'), findsNothing);

      await tester.tap(find.text('Show 2 offline devices'));
      await tester.pumpAndSettle();
      expect(find.text('Old tablet'), findsOneWidget);
      expect(find.text('Old PC'), findsOneWidget);

      await tester.tap(find.text('Hide offline devices'));
      await tester.pumpAndSettle();
      expect(find.text('Old tablet'), findsNothing);
      expect(find.text('Show 2 offline devices'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a search finds them without the fold', (tester) async {
      workflow.deviceService.myDevices.addAll([
        device('on', 'Work laptop', online: true),
        device('off', 'Old tablet', online: false),
      ]);
      await openSheet(tester);
      expect(find.text('Old tablet'), findsNothing);

      await tester.enterText(find.byType(TextField), 'tablet');
      await tester.pumpAndSettle();
      expect(find.text('Old tablet'), findsOneWidget);
      expect(find.textContaining('offline device'), findsNothing);
    });

    testWidgets('are listed when they are all there is', (tester) async {
      workflow.deviceService.myDevices
          .add(device('off', 'Old tablet', online: false));
      await openSheet(tester);
      expect(find.text('Old tablet'), findsOneWidget);
      expect(find.textContaining('offline device'), findsNothing);
    });
  });
}
