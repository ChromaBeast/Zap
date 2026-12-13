import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/remote_share/widgets/send_target_picker_sheet.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/targets/send_target_preferences_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';
import 'package:zap/features/transfers/shared/widgets/sections/device_picker_card.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/zap.dart';

import '../../../../shared/get_storage_test_support.dart';

class _Workflow extends Mock implements RemoteShareWorkflow {
  @override
  final selectedFiles = <ShareableFile>[].signal;
  @override
  final sendMode = TransferSendMode.local.signal;
  @override
  final deviceService = _Devices();
}

class _Discovery extends Mock implements OfflineNearbyService {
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
  bool isLikelySameLocalNetwork(DeviceModel? device) => false;
}

void main() {
  setUp(() async {
    await Zap.reset();
    Zap.testMode = true;
  });
  tearDown(Zap.reset);

  testWidgets('sheet uses home recipient rows and last recipient is reachable',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final storage = (await tester
        .runAsync(() => initTestStorage('shared_recipient_rows')))!;
    final workflow = _Workflow();
    workflow.sendMode.value = TransferSendMode.auto;
    final discovery = _Discovery();
    discovery.nearbyPeers.add(LocalNearbyPeer(
      uid: 'nearby-user',
      displayName: 'Nearby phone',
      deviceId: 'nearby-device',
      publicKey: '',
      expiresAt: DateTime.now().add(const Duration(minutes: 1)),
      address: '192.168.1.2',
      port: 1234,
      visibility: 'nearby',
    ));
    final friends = _Friends();
    friends.friends.assignAll(List.generate(
      6,
      (index) => Friend(
        id: 'friend-$index',
        userId: 'owner',
        friendUserId: 'friend-$index',
        friendEmail: 'friend$index@example.com',
        friendDisplayName: 'Friend $index',
        addedAt: DateTime.now(),
      ),
    ));
    workflow.deviceService.myDevices.add(DeviceModel(
      id: 'last-device',
      name: 'Last Windows laptop',
      os: 'windows',
      lastSeen: DateTime.now(),
      isOnline: false,
    ));
    final auth = _Auth();
    when(auth.currentUser).thenReturn(null);
    Zap.put<OfflineNearbyService>(discovery);
    Zap.put<FriendsService>(friends);
    Zap.put<AuthService>(auth);
    Zap.put(SendTargetPreferencesService(storage: storage));
    await tester.pumpWidget(MaterialApp(
      navigatorKey: appRootNavigatorKey,
      theme: ThemeData.dark(),
      home: const Scaffold(body: SizedBox()),
    ));
    showSendTargetPickerSheet(workflow, allowChangeFiles: false);
    await tester.pumpAndSettle();
    final scrollable = find.descendant(
        of: find.byType(CustomScrollView),
        matching: find.byWidgetPredicate((widget) =>
            widget is Scrollable &&
            widget.axisDirection == AxisDirection.down));
    // The offline laptop is folded until asked for.
    expect(find.text('Last Windows laptop'), findsNothing);
    await tester.scrollUntilVisible(find.text('Show 1 offline device'), 100,
        scrollable: scrollable);
    await tester.ensureVisible(find.text('Show 1 offline device'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show 1 offline device'));
    await tester.pumpAndSettle();
    await tester.drag(scrollable, const Offset(0, 2000));
    await tester.pumpAndSettle();
    // Same order as Home: nearby, own devices, then friends.
    for (final label in ['Nearby phone', 'Last Windows laptop', 'Friend 5']) {
      await tester.scrollUntilVisible(find.text(label), 100,
          scrollable: scrollable);
      await tester.pumpAndSettle();
      expect(
          find.ancestor(
              of: find.text(label), matching: find.byType(CircularTargetCard)),
          findsOneWidget);
      if (label == 'Last Windows laptop') {
        expect(
            find.descendant(
                of: find.ancestor(
                    of: find.text(label),
                    matching: find.byType(CircularTargetCard)),
                matching: find.text('Offline')),
            findsOneWidget);
      }
    }
    final lastRow = find.ancestor(
        of: find.text('Friend 5'), matching: find.byType(CircularTargetCard));
    await tester.ensureVisible(lastRow);
    await tester.pumpAndSettle();
    expect(tester.getRect(lastRow).bottom, lessThanOrEqualTo(616));
    expect(tester.takeException(), isNull);
    appRootNavigatorKey.currentState!.pop();
    await tester.pumpAndSettle();
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.windows]) {
    testWidgets(
        'recipient sheet scrolls with large text and keyboard on $platform',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      final storage =
          (await tester.runAsync(() => initTestStorage('recipient_sheet')))!;
      final workflow = _Workflow();
      final discovery = _Discovery();
      final friends = _Friends();
      final auth = _Auth();

      workflow.selectedFiles.assignAll([
        ShareableFile(
            name: 'Family holiday photographs and memories from summer.zip',
            size: 100),
      ]);
      when(auth.currentUser).thenReturn(null);
      Zap.put<OfflineNearbyService>(discovery);
      Zap.put<FriendsService>(friends);
      Zap.put<AuthService>(auth);
      Zap.put(SendTargetPreferencesService(storage: storage));
      await tester.pumpWidget(MaterialApp(
        navigatorKey: appRootNavigatorKey,
        theme: ThemeData.dark().copyWith(platform: platform),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.6)),
          child: child!,
        ),
        home: const Scaffold(body: SizedBox()),
      ));
      showSendTargetPickerSheet(workflow, allowChangeFiles: true);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Send to'), findsOneWidget);
      expect(find.byType(CustomScrollView), findsOneWidget);
      await tester.ensureVisible(find.byType(TextField));
      await tester.pumpAndSettle();
      expect(find.byType(TextField).hitTestable(), findsOneWidget);
      await tester.tap(find.byType(TextField));
      tester.view.viewInsets = const FakeViewPadding(bottom: 280);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(TextField));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final fieldBounds = tester.getRect(find.byType(TextField));
      expect(fieldBounds.bottom, lessThanOrEqualTo(360));
      await tester.enterText(find.byType(TextField), 'Laptop');
      await tester.pump();
      expect(find.text('Laptop'), findsOneWidget);
      expect(tester.takeException(), isNull);
      appRootNavigatorKey.currentState!.pop();
      await tester.pumpAndSettle();
    });
  }
}
