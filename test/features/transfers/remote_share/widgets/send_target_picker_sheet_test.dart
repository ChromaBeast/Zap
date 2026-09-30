import 'package:flutter/material.dart';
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
}

void main() {
  setUp(() async {
    await Zap.reset();
    Zap.testMode = true;
  });
  tearDown(Zap.reset);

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
