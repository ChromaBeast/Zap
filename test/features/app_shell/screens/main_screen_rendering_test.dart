import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/features/app_shell/screens/home_screen.dart';
import 'package:zap/features/app_shell/screens/radar_screen.dart';
import 'package:zap/features/friends/screens/friends_screen.dart';
import 'package:zap/features/transfers/history/screens/history_screen.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/providers/session_providers.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/targets/send_target_preferences_service.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/friend_share/controllers/friend_share_workflow.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/features/app_shell/controllers/main_shell_state.dart';
import 'package:zap/app/theme/theme_settings_state.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/shared/services/system/notification/notification_service.dart'
    as sys;
import 'package:zap/features/transfers/shared/services/smart_transfer_coordinator.dart';
import 'package:zap/features/transfers/shared/services/transfer_workflow_warmup_service.dart';
import 'package:zap/shared/services/system/storage/storage_health_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_telemetry_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_log_file_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/orchestration/transfer_orchestration_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_service.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/lan_discovery_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/progress/transfer_progress_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/workflow/incoming_transfer_workflow_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/workflow/remote_send_workflow_service.dart';
import 'package:zap/features/transfers/qr_share/services/qr_module_manager.dart';
import 'package:zap/features/transfers/shared/services/share/share_service.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_reservation_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/transfer_transport_override_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/automation/transfer_automation_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/transfer_feature_flags_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/features/transfers/shared/services/targets/send_schedule_preset_service.dart';
import 'package:zap/shared/services/system/locale/locale_service.dart';
import 'package:zap/shared/services/system/onboarding/onboarding_service.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/shared/services/system/shorebird/shorebird_service.dart';
import 'package:zap/shared/services/system/app_update/app_update_service.dart';
import 'package:zap/shared/services/system/storage/secure_storage_service.dart';
import 'package:zap/shared/services/system/storage/sensitive_data_cipher_service.dart';
import 'package:zap/shared/services/system/storage/encrypted_local_storage_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:get_storage/get_storage.dart';

import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/models/friend_request_model.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/features/transfers/history/models/history_filter_models.dart';
import 'package:zap/features/app_shell/models/nav_badge_state.dart';

import '../../../shared/get_storage_test_support.dart';

class FakeUser extends Fake implements fb.User {
  @override
  String get uid => 'test-user-uid';
  @override
  String get displayName => 'Test User';
  @override
  String get email => 'test@example.com';
  @override
  bool get emailVerified => true;
  @override
  bool get isAnonymous => false;
}

mixin ListenableFake on Fake implements Listenable {
  @override
  void addListener(VoidCallback listener) {}
  @override
  void removeListener(VoidCallback listener) {}

  void onInit() {}
  void onClose() {}
}

class FakeAuthService extends Fake with ListenableFake implements AuthService {
  final _user = NullableAppSignal<fb.User>(FakeUser());
  @override
  fb.User? get currentUser => FakeUser();
  @override
  fb.User? get user => _user.value;
  @override
  bool get isReady => true;
  @override
  bool get hasVerifiedSession => true;
  @override
  bool get needsEmailVerification => false;
  @override
  Stream<fb.User?> get userChanges => Stream.value(FakeUser());
  @override
  void onInit() {}
  @override
  void onClose() {}
  @override
  String? get currentUserId => 'test-user-uid';
}

class FakeFriendsService extends Fake
    with ListenableFake
    implements FriendsService {
  @override
  final friends = <Friend>[].signal;
  @override
  final incomingRequests = <FriendRequest>[].signal;
  void ensureListening() {}
  void refreshPresence() {}
}

class FakeFriendsFeatureState extends Fake
    with ListenableFake
    implements FriendsFeatureState {
  @override
  final friends = <Friend>[].signal;
  @override
  final incomingRequests = <FriendRequest>[].signal;
  @override
  bool get isLoading => false;
  @override
  final listQuery = ''.signal;
}

class FakeDeviceService extends Fake
    with ListenableFake
    implements DeviceService {
  @override
  final myDevices = <DeviceModel>[].signal;
  void goOnline() {}
  void goOffline() {}
  @override
  String? get currentDeviceId => 'test-device-id';
  @override
  String? get currentLocalNetworkPrefix => '192.168.1';
  @override
  bool isLikelySameLocalNetwork(DeviceModel? device) => true;
}

class FakeOfflineNearbyService extends Fake
    with ListenableFake
    implements OfflineNearbyService {
  @override
  final nearbyPeers = <LocalNearbyPeer>[].signal;
  @override
  final activeTransfers = <ActiveTransfer>[].signal;
  @override
  final isDiscoverable = false.signal;
  @override
  final availability = LocalNearbyAvailability.ready().signal;
  @override
  void startWatchingNearby() {}
}

class FakeNearbyNativeTransportService extends Fake
    with ListenableFake
    implements NearbyNativeTransportService {
  @override
  final nearbyPeers = <LocalNearbyPeer>[].signal;
  @override
  final activeTransfers = <ActiveTransfer>[].signal;
}

class FakeSendTargetPreferencesService extends Fake
    with ListenableFake
    implements SendTargetPreferencesService {}

class FakeRemoteShareWorkflow extends Fake
    with ListenableFake
    implements RemoteShareWorkflow {
  @override
  final activeRemoteTransfers = <ActiveTransfer>[];
}

class FakeFriendShareWorkflow extends Fake
    with ListenableFake
    implements FriendShareWorkflow {
  @override
  final transfers = <ActiveTransfer>[];
}

class FakeHistoryFeatureState extends Fake
    with ListenableFake
    implements HistoryFeatureState {
  @override
  final history = <TransferHistoryTableData>[].signal;
  @override
  final recentTerminalHistory = <TransferHistoryTableData>[].signal;
  @override
  final searchQuery = ''.signal;
  @override
  final filterState = const HistoryFilterState().signal;
  @override
  final bulkState = const HistoryBulkSelectionState().signal;

  @override
  List<TransferHistoryTableData> get filteredHistory => [];

  @override
  HistoryAnalyticsSnapshot get analytics => const HistoryAnalyticsSnapshot(
        total: 0,
        sentCount: 0,
        receivedCount: 0,
        totalBytes: 0,
        successCount: 0,
        failureCount: 0,
        trendDeltaCount: 0,
        trendPercent: 0.0,
      );
}

class FakeHistoryService extends Fake
    with ListenableFake
    implements HistoryService {
  @override
  Stream<List<TransferHistoryTableData>> watchHistory({int? limit}) =>
      Stream.value([]);
  @override
  Stream<List<TransferHistoryTableData>> watchTerminalHistory({int? limit}) =>
      Stream.value([]);
  @override
  Future<List<TransferHistoryTableData>> getHistory({int? limit}) async => [];
}

class FakeTransferHistoryMetadataService extends Fake
    with ListenableFake
    implements TransferHistoryMetadataService {}

class FakeMainShellState extends Fake
    with ListenableFake
    implements MainShellState {
  @override
  final selectedIndex = 0;
  @override
  final navBadges = const NavBadgeState().signal;
  @override
  void changeIndex(int index) {}
}

class FakeWebRTCManager extends Fake
    with ListenableFake
    implements WebRTCManager {
  @override
  void dispose() {}
}

class FakeTransferSessionService extends Fake
    with ListenableFake
    implements TransferSessionService {}

class FakeTransferSessionReservationService extends Fake
    with ListenableFake
    implements TransferSessionReservationService {}

class FakeTransferTransportOverrideService extends Fake
    with ListenableFake
    implements TransferTransportOverrideService {}

class FakeTransferFeatureFlagsService extends Fake
    with ListenableFake
    implements TransferFeatureFlagsService {}

class FakeReceivePreferencesService extends Fake
    with ListenableFake
    implements ReceivePreferencesService {}

class FakeSendSchedulePresetService extends Fake
    with ListenableFake
    implements SendSchedulePresetService {}

class FakeTransferAutomationService extends Fake
    with ListenableFake
    implements TransferAutomationService {}

class FakeTransferRecoveryService extends Fake
    with ListenableFake
    implements TransferRecoveryService {}

class FakeStorageHealthService extends Fake
    with ListenableFake
    implements StorageHealthService {}

class FakeTransferLogFileService extends Fake
    with ListenableFake
    implements TransferLogFileService {
  @override
  Future<TransferLogFileService> init() async => this;
}

class FakeTransferTelemetryService extends Fake
    with ListenableFake
    implements TransferTelemetryService {}

class FakeTransferOrchestrationService extends Fake
    with ListenableFake
    implements TransferOrchestrationService {}

class FakeDirectTransferService extends Fake
    with ListenableFake
    implements DirectTransferService {}

class FakeLanDirectTransportService extends Fake
    with ListenableFake
    implements LanDirectTransportService {
  @override
  final activeTransfers = <ActiveTransfer>[].signal;
}

class FakeLanDiscoveryService extends Fake
    with ListenableFake
    implements LanDiscoveryService {}

class FakeTransferRequestService extends Fake
    with ListenableFake
    implements TransferRequestService {}

class FakeTransferProgressService extends Fake
    with ListenableFake
    implements TransferProgressService {}

class FakeIncomingTransferWorkflowService extends Fake
    with ListenableFake
    implements IncomingTransferWorkflowService {}

class FakeRemoteSendWorkflowService extends Fake
    with ListenableFake
    implements RemoteSendWorkflowService {}

class FakeQRModuleManager extends Fake
    with ListenableFake
    implements QRModuleManager {}

class FakeNotificationService extends Fake
    with ListenableFake
    implements NotificationService {
  Future<void> init() async {}
  @override
  void cleanup() {}
}

class FakeShareService extends Fake
    with ListenableFake
    implements ShareService {}

class FakeSmartTransferCoordinator extends Fake
    with ListenableFake
    implements SmartTransferCoordinator {}

class FakeTransferWorkflowWarmupService extends Fake
    with ListenableFake
    implements TransferWorkflowWarmupService {
  @override
  bool get hasWarmControllers => true;
  @override
  Future<void> warmConnectivity() async {}
  @override
  Future<void> warmControllers() async {}
}

class FakeSystemNoticeService extends Fake
    with ListenableFake
    implements sys.SystemNoticeService {
  @override
  Stream<int> watchUnreadCount() => Stream.value(0);
  @override
  Stream<List<SystemNoticesTableData>> watchNotices() => Stream.value([]);
}

class FakeAppUpdateService extends Fake
    with ListenableFake
    implements AppUpdateService {
  @override
  final showGate = false;
  @override
  final isChecking = false;
  @override
  final isBlockingUpdateRequired = false;
  @override
  final currentVersionLabel = '1.0.0';
  @override
  final title = '';
  @override
  final message = '';
  @override
  final primaryActionLabel = '';
  @override
  final primaryActionEnabled = false;
  @override
  final hasCompletedInitialCheck = false.signal;
}

Future<void> setupFakes() async {
  Zap.reset();
  Zap.testMode = true;

  final storage = await initTestStorage('screen_render_test');

  // Register all dependencies in Zap
  Zap.put<GetStorage>(storage);
  Zap.put<AuthService>(FakeAuthService());
  Zap.put<FriendsService>(FakeFriendsService());
  Zap.put<FriendsFeatureState>(FakeFriendsFeatureState());
  Zap.put<DeviceService>(FakeDeviceService());
  Zap.put<OfflineNearbyService>(FakeOfflineNearbyService());
  Zap.put<NearbyNativeTransportService>(FakeNearbyNativeTransportService());
  Zap.put<SendTargetPreferencesService>(FakeSendTargetPreferencesService());
  Zap.put<RemoteShareWorkflow>(FakeRemoteShareWorkflow());
  Zap.put<FriendShareWorkflow>(FakeFriendShareWorkflow());
  Zap.put<HistoryFeatureState>(FakeHistoryFeatureState());
  Zap.put<HistoryService>(FakeHistoryService());
  Zap.put<TransferHistoryMetadataService>(FakeTransferHistoryMetadataService());
  Zap.put<MainShellState>(FakeMainShellState());
  Zap.put<WebRTCManager>(FakeWebRTCManager());
  Zap.put<TransferSessionService>(FakeTransferSessionService());
  Zap.put<TransferSessionReservationService>(
      FakeTransferSessionReservationService());
  Zap.put<TransferTransportOverrideService>(
      FakeTransferTransportOverrideService());
  Zap.put<TransferFeatureFlagsService>(FakeTransferFeatureFlagsService());
  Zap.put<ReceivePreferencesService>(FakeReceivePreferencesService());
  Zap.put<SendSchedulePresetService>(FakeSendSchedulePresetService());
  Zap.put<AppUpdateService>(FakeAppUpdateService());
  Zap.put<SecureStorageService>(SecureStorageService());
  Zap.put<SensitiveDataCipherService>(SensitiveDataCipherService());
  Zap.put<EncryptedLocalStorageService>(EncryptedLocalStorageService());
  Zap.put<sys.SystemNoticeService>(FakeSystemNoticeService());

  // Register simple mock services for themes/locale/onboarding
  Zap.put<ThemeSettingsState>(ThemeSettingsState(storage: storage));
  Zap.put<LocaleService>(LocaleService(storage: storage));
  Zap.put<OnboardingService>(OnboardingService(storage: storage));
  Zap.put<PermissionService>(PermissionService());
  Zap.put<ShorebirdService>(ShorebirdService());
  Zap.put<AppUpdateService>(FakeAppUpdateService());
  Zap.put<SecureStorageService>(SecureStorageService());
  Zap.put<SensitiveDataCipherService>(SensitiveDataCipherService());
  Zap.put<EncryptedLocalStorageService>(EncryptedLocalStorageService());
}

Widget wrapWithRiverpod(Widget child) {
  return ProviderScope(
    overrides: [
      appShellServicesProvider.overrideWith((ref) {}),
      authenticatedSessionServicesProvider.overrideWith((ref) {}),
      transferWorkflowWarmupServiceProvider
          .overrideWith((ref) => FakeTransferWorkflowWarmupService()),
    ],
    child: MaterialApp(
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  testWidgets('HomeScreen Rendering Test', (WidgetTester tester) async {
    await tester.runAsync(() => setupFakes());
    await tester.pumpWidget(wrapWithRiverpod(const HomeScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    debugPrint('HomeScreen rendered successfully!');
  });

  testWidgets('RadarScreen Rendering Test', (WidgetTester tester) async {
    await tester.runAsync(() => setupFakes());
    await tester.pumpWidget(wrapWithRiverpod(const RadarScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    debugPrint('RadarScreen rendered successfully!');
  });

  testWidgets('FriendsScreen Rendering Test', (WidgetTester tester) async {
    await tester.runAsync(() => setupFakes());
    await tester.pumpWidget(wrapWithRiverpod(const FriendsScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    debugPrint('FriendsScreen rendered successfully!');
  });

  testWidgets('HistoryScreen Rendering Test', (WidgetTester tester) async {
    await tester.runAsync(() => setupFakes());
    await tester.pumpWidget(wrapWithRiverpod(const HistoryScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    debugPrint('HistoryScreen rendered successfully!');
  });
}
