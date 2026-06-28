
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/bootstrap/app_app.dart';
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
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_reservation_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/transfer_transport_override_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/transfer_feature_flags_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/shared/services/system/app_update/app_update_service.dart';
import 'package:zap/shared/services/system/storage/secure_storage_service.dart';
import 'package:zap/shared/services/system/storage/sensitive_data_cipher_service.dart';
import 'package:zap/shared/services/system/storage/encrypted_local_storage_service.dart';
import 'package:zap/shared/services/system/notification/notification_service.dart' as sys;
import 'package:zap/app/theme/theme_settings_state.dart';
import 'package:zap/shared/services/system/locale/locale_service.dart';
import 'package:zap/shared/services/system/onboarding/onboarding_service.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/shared/services/system/shorebird/shorebird_service.dart';
import 'package:get_storage/get_storage.dart';
import '../test/shared/get_storage_test_support.dart';

// Fake implementations for the test
class _FakeAuthService extends Fake implements AuthService {
  @override
  bool get hasVerifiedSession => true;
  @override
  User? get currentUser => null;
}

class _FakeFriendsService extends Fake implements FriendsService {}
class _FakeFriendsFeatureState extends Fake implements FriendsFeatureState {}
class _FakeDeviceService extends Fake implements DeviceService {}
class _FakeOfflineNearbyService extends Fake implements OfflineNearbyService {}
class _FakeNearbyNativeTransportService extends Fake implements NearbyNativeTransportService {}
class _FakeSendTargetPreferencesService extends Fake implements SendTargetPreferencesService {}
class _FakeRemoteShareWorkflow extends Fake implements RemoteShareWorkflow {}
class _FakeFriendShareWorkflow extends Fake implements FriendShareWorkflow {}
class _FakeHistoryFeatureState extends Fake implements HistoryFeatureState {}
class _FakeHistoryService extends Fake implements HistoryService {}
class _FakeTransferHistoryMetadataService extends Fake implements TransferHistoryMetadataService {}
class _FakeMainShellState extends Fake implements MainShellState {}
class _FakeWebRTCManager extends Fake implements WebRTCManager {}
class _FakeTransferSessionService extends Fake implements TransferSessionService {}
class _FakeTransferSessionReservationService extends Fake implements TransferSessionReservationService {}
class _FakeTransferTransportOverrideService extends Fake implements TransferTransportOverrideService {}
class _FakeTransferFeatureFlagsService extends Fake implements TransferFeatureFlagsService {}
class _FakeReceivePreferencesService extends Fake implements ReceivePreferencesService {}
class _FakeAppUpdateService extends Fake implements AppUpdateService {
  @override
  bool get showGate => false;
  @override
  AppSignalBool get hasCompletedInitialCheck => true.signal;
  @override
  bool get isChecking => false;
  @override
  bool get isBlockingUpdateRequired => false;
  @override
  String get currentVersionLabel => '1.0.0';
  @override
  String get title => '';
  @override
  String get message => '';
  @override
  String get primaryActionLabel => '';
  @override
  bool get primaryActionEnabled => false;
}
class _FakeSystemNoticeService extends Fake implements sys.SystemNoticeService {}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('E2E Login & Home Flow Integration Test', () {
    testWidgets('boots up app and renders successfully', (tester) async {
      Zap.reset();
      Zap.testMode = true;

      final storage = await initTestStorage('integration_test_storage');
      Zap.put<GetStorage>(storage);
      Zap.put<AuthService>(_FakeAuthService());
      Zap.put<FriendsService>(_FakeFriendsService());
      Zap.put<FriendsFeatureState>(_FakeFriendsFeatureState());
      Zap.put<DeviceService>(_FakeDeviceService());
      Zap.put<OfflineNearbyService>(_FakeOfflineNearbyService());
      Zap.put<NearbyNativeTransportService>(_FakeNearbyNativeTransportService());
      Zap.put<SendTargetPreferencesService>(_FakeSendTargetPreferencesService());
      Zap.put<RemoteShareWorkflow>(_FakeRemoteShareWorkflow());
      Zap.put<FriendShareWorkflow>(_FakeFriendShareWorkflow());
      Zap.put<HistoryFeatureState>(_FakeHistoryFeatureState());
      Zap.put<HistoryService>(_FakeHistoryService());
      Zap.put<TransferHistoryMetadataService>(_FakeTransferHistoryMetadataService());
      Zap.put<MainShellState>(_FakeMainShellState());
      Zap.put<WebRTCManager>(_FakeWebRTCManager());
      Zap.put<TransferSessionService>(_FakeTransferSessionService());
      Zap.put<TransferSessionReservationService>(_FakeTransferSessionReservationService());
      Zap.put<TransferTransportOverrideService>(_FakeTransferTransportOverrideService());
      Zap.put<TransferFeatureFlagsService>(_FakeTransferFeatureFlagsService());
      Zap.put<ReceivePreferencesService>(_FakeReceivePreferencesService());
      Zap.put<AppUpdateService>(_FakeAppUpdateService());
      Zap.put<SecureStorageService>(SecureStorageService());
      Zap.put<SensitiveDataCipherService>(SensitiveDataCipherService());
      Zap.put<EncryptedLocalStorageService>(EncryptedLocalStorageService());
      Zap.put<sys.SystemNoticeService>(_FakeSystemNoticeService());
      Zap.put<ThemeSettingsState>(ThemeSettingsState(storage: storage));
      Zap.put<LocaleService>(LocaleService(storage: storage));
      Zap.put<OnboardingService>(OnboardingService(storage: storage));
      Zap.put<PermissionService>(PermissionService());
      Zap.put<ShorebirdService>(ShorebirdService());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appShellServicesProvider.overrideWith((ref) {}),
            authenticatedSessionServicesProvider.overrideWith((ref) {}),
          ],
          child: const AppApp(),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(AppApp), findsOneWidget);
    });
  });
}
