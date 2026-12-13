@TestOn('browser')
library;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/app/providers/session_providers.dart';
import 'package:zap/features/profile/widgets/settings/connection_routing_sheet.dart';
import 'package:zap/features/profile/widgets/settings/desktop_settings_card.dart';
import 'package:zap/features/profile/widgets/settings/transfers_settings_card.dart';
import 'package:zap/features/transfers/file_selection/widgets/add_files_menu_button.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/connection_preferences.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';
import 'package:zap/features/transfers/shared/widgets/sections/transfer_mode_selector.dart';
import 'package:zap/shared/services/device/foreground_service_manager.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/shared/services/system/storage/storage_health_service.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog_destination_card.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/services/system/shorebird/shorebird_service.dart';
import 'package:zap/shared/services/system/shorebird/shorebird_update_result.dart';
import 'package:zap/shared/utils/capability_detector.dart';
import 'package:zap/shared/utils/platform_detector.dart';

void main() {
  setUpAll(() async => GetStorage.init());
  tearDown(() async {
    debugDefaultTargetPlatformOverride = null;
    await Zap.reset();
  });

  test('browser never inherits native capabilities from its host OS', () {
    for (final platform in TargetPlatform.values) {
      debugDefaultTargetPlatformOverride = platform;
      expect(PlatformDetector.platformName, 'web');
      expect(PlatformDetector.isMobile, isFalse);
      expect(PlatformDetector.isDesktop, isFalse);
      expect(CapabilityDetector.hasLanTransportSupport(), isFalse);
      expect(CapabilityDetector.hasNearbyDiscoverySupport(), isFalse);
      expect(CapabilityDetector.hasDirectoryPickerSupport(), isFalse);
      expect(CapabilityDetector.hasNativeUpdateSupport(), isFalse);
      expect(CapabilityDetector.hasNotificationSupport(), isFalse);
      expect(CapabilityDetector.hasBackgroundServiceSupport(), isFalse);
      expect(CapabilityDetector.hasFirebaseMessagingSupport(), isFalse);
      expect(CapabilityDetector.hasFilePickerSupport(), isTrue);
      expect(CapabilityDetector.hasWebRTCSupport(), isTrue);
      expect(
          CapabilityDetector.hasCameraSupport(), isTrue); // Chrome localhost.
    }
  });

  test('browser permissions and transfer leases never invoke native plugins',
      () async {
    final permissions = PermissionService();
    expect(await permissions.isCameraPermissionGranted(), isTrue);
    expect(await permissions.requestCameraPermission(), isTrue);
    expect(await permissions.isLocationPermissionGranted(), isTrue);
    expect(await permissions.getNotificationPermissionState(),
        NotificationPermissionState.notRequired);
    expect(await permissions.openSystemSettings(), isFalse);
    await ForegroundServiceManager.initialize();
    await ForegroundServiceManager.start(transferId: 'browser-transfer');
    expect(ForegroundServiceManager.isRunning, isTrue);
    await ForegroundServiceManager.stop(transferId: 'browser-transfer');
    expect(ForegroundServiceManager.isRunning, isFalse);
  });

  test('browser notification facade needs no Firebase or native plugins',
      () async {
    final service = NotificationService();
    await service.init();
    expect(await service.getToken(), isNull);
    await service.cancelTransferNotification('browser-transfer');
    service.cleanup();
  });

  test('browser receive preparation skips native paths and disk probes',
      () async {
    final preferences = ReceivePreferencesService();
    preferences.updateDefaults(destinationDirectory: '/old/native/path');
    expect(await preferences.initialDirectory(), 'Browser Downloads');
    final health = await StorageHealthService().checkIncomingCapacity(
      directoryPath: '/old/native/path',
      bytesNeeded: 1024,
    );
    expect(health.writable, isTrue);
    expect(health.enoughSpace, isTrue);
    expect(health.availableBytes, isNull);
  });

  testWidgets(
      'browser receive dialog delegates destination and duplicate names',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
      body: TransferAcceptDestinationCard(
        destinationDirectory: '/old/native/path',
        availableBytes: null,
        canChooseDirectory: false,
        isPickingDirectory: false,
        duplicatePolicy: DuplicateNamePolicy.rename,
        onPickDirectory: () => throw StateError('native picker'),
        onSelectPolicy: (_) => throw StateError('native duplicate policy'),
      ),
    )));
    expect(find.text('Browser Downloads'), findsOneWidget);
    expect(find.text('/old/native/path'), findsNothing);
    expect(find.byType(ChoiceChip), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('browser updater stays unavailable without constructing native plugin',
      () async {
    final service = ShorebirdService();
    service.onInit();
    expect((await service.refreshStatus()).outcome,
        ShorebirdUpdateOutcome.unavailable);
    expect((await service.downloadUpdate()).outcome,
        ShorebirdUpdateOutcome.unavailable);
    await service.restartApp();
    service.onClose();
  });

  testWidgets('browser offers file categories without native folder picking',
      (tester) async {
    final workflow = _Workflow();
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: AddFilesMenuButton(controller: workflow))));
    await tester.tap(find.text('Add files'));
    await tester.pumpAndSettle();
    expect(find.text('Folders'), findsNothing);
    await tester.tap(find.text('Images'));
    await tester.pumpAndSettle();
    expect(workflow.pickedType, FileType.image);
    expect(tester.takeException(), isNull);
  });

  testWidgets('browser hides native settings and local transfer mode',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Column(children: [
      const DesktopSettingsCard(),
      TransferModeSelector(mode: TransferSendMode.local, onChanged: (_) {}),
    ]))));
    expect(find.byType(SegmentedButton<TransferSendMode>), findsNothing);
    expect(find.textContaining('internet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('browser receive settings never resolve a native directory',
      (tester) async {
    final preferences = _ReceivePreferences();
    await tester.pumpWidget(ProviderScope(
        overrides: [
          receivePreferencesServiceProvider.overrideWithValue(preferences),
        ],
        child:
            const MaterialApp(home: Scaffold(body: TransfersSettingsCard()))));
    expect(find.text('Downloads are saved by your browser.'), findsOneWidget);
    expect(find.text('Change'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('stale Force LAN preference reads as Auto in browser',
      (tester) async {
    await GetStorage()
        .write(ConnectionPreferences.legacyRoutingModeKey, 'local_lan');
    await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: ConnectionRoutingSheet())));
    expect(find.text('Force Local Network (LAN)'), findsNothing);
    expect(ConnectionPreferences(GetStorage()).sendMode, TransferSendMode.auto);
    expect(tester.takeException(), isNull);
  });
}

class _Workflow extends Fake implements RemoteShareWorkflow {
  FileType? pickedType;
  @override
  Future<void> pickFiles(
      {FileType type = FileType.any,
      List<String>? allowedExtensions,
      bool replaceSelection = false}) async {
    pickedType = type;
  }
}

class _ReceivePreferences extends Fake implements ReceivePreferencesService {
  @override
  String? get defaultDirectory => null;
  @override
  Future<String> initialDirectory() =>
      throw StateError('Browser must never resolve a native directory');
  @override
  DuplicateNamePolicy get duplicatePolicy => DuplicateNamePolicy.rename;
  @override
  bool get silentReceiveTrusted => false;
  @override
  int get trustedFriendCount => 0;
}
