import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/targets/send_target_preferences_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/orchestration/transfer_orchestration_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/progress/transfer_progress_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_telemetry_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/storage/sensitive_data_cipher_service.dart';
import 'package:zap/shared/state/zap.dart';

import '../../../../shared/get_storage_test_support.dart';

part 'recipient_first_send_flow_test_fakes.dart';

final _file = ShareableFile(name: 'sample.txt', size: 10);
final _friend = Friend(
  id: 'friend',
  userId: 'me',
  friendUserId: 'recipient',
  friendEmail: 'recipient@example.test',
  friendDisplayName: 'Test contact',
  addedAt: DateTime(2026),
);

Future<_Workflow> _mount(WidgetTester tester,
    {String target = 'friend'}) async {
  tester.view.physicalSize = const Size(720, 1280);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final storage = (await tester.runAsync(() => initTestStorage('send_flow')))!;
  final friends = _Friends();
  final devices = _Devices();
  final discovery = _Discovery();
  if (target == 'friend') friends.friends.add(_friend);
  if (target == 'device') {
    devices.myDevices.add(DeviceModel(
      id: 'device',
      name: 'Test device',
      os: 'Windows',
      lastSeen: DateTime.now(),
      isOnline: false,
    ));
  }
  if (target == 'nearby') {
    discovery.nearbyPeers.add(LocalNearbyPeer(
      uid: 'recipient',
      deviceId: 'nearby',
      displayName: 'Nearby receiver',
      publicKey: 'test-key',
      expiresAt: DateTime(2100),
      address: '192.0.2.1',
      port: 1234,
      visibility: 'nearby',
    ));
  }
  final auth = _Auth();
  Zap.put<AuthService>(auth);
  Zap.put<FriendsService>(friends);
  Zap.put<OfflineNearbyService>(discovery);
  Zap.put(SendTargetPreferencesService(storage: storage));
  final workflow = _Workflow(auth, friends, devices);
  await tester.pumpWidget(MaterialApp(
    navigatorKey: appRootNavigatorKey,
    home: const Scaffold(body: SizedBox()),
  ));
  return workflow;
}

void main() {
  setUp(() async {
    await Zap.reset();
    Zap.testMode = true;
  });
  tearDown(Zap.reset);

  testWidgets('Send opens recipients before picking and discards stale files',
      (tester) async {
    final workflow = await _mount(tester);
    workflow.selectedFiles.add(_file);
    final flow = workflow.beginUnifiedSendFlow();
    await tester.pumpAndSettle();
    expect(find.text('Choose a recipient, then select files.'), findsOneWidget);
    expect(find.text('Change files'), findsNothing);
    expect(workflow.selectedFiles, isEmpty);
    expect(workflow.events, isEmpty);
    appRootNavigatorKey.currentState!.pop();
    await tester.pumpAndSettle();
    await flow;
    expect(workflow.events, isEmpty);
  });

  for (final target in ['friend', 'device', 'nearby']) {
    for (final accepted in [true, false]) {
      testWidgets('$target picks after selection; picker accepted=$accepted',
          (tester) async {
        final workflow = await _mount(tester, target: target);
        final flow = workflow.beginUnifiedSendFlow();
        await tester.pumpAndSettle();
        final label = switch (target) {
          'friend' => 'Test contact',
          'device' => 'Test device',
          _ => 'Nearby receiver',
        };
        expect(workflow.events, isEmpty);
        await tester.ensureVisible(find.text(label));
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        await flow;
        expect(workflow.events, ['pick']);
        workflow.picker.complete(accepted);
        await tester.pumpAndSettle();
        expect(
            workflow.events, accepted ? ['pick', '$target:$target'] : ['pick']);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('Prepared clipboard/composer files retain their recipient path',
      (tester) async {
    final workflow = await _mount(tester);
    workflow.selectedFiles.add(_file);
    final flow = workflow.showSendTargetPicker(allowChangeFiles: false);
    await tester.pumpAndSettle();
    expect(find.text('Choose a recipient for sample.txt.'), findsOneWidget);
    await tester.ensureVisible(find.text('Test contact'));
    await tester.tap(find.text('Test contact'));
    await tester.pumpAndSettle();
    await flow;
    expect(workflow.events, ['friend:friend']);
    expect(workflow.selectedFiles.single, same(_file));
  });
}
