part of 'main_screen_rendering_test.dart';

Future<void> setupFakes() async {
  await Zap.reset();
  Zap.testMode = true;

  final storage = await initTestStorage('screen_render_test');

  Zap.put<GetStorage>(storage);
  Zap.put<AuthService>(FakeAuthService());
  Zap.put<FriendsService>(FakeFriendsService());
  Zap.put<FriendsFeatureState>(FakeFriendsFeatureState());
  Zap.put<DeviceService>(FakeDeviceService());
  Zap.put<OfflineNearbyService>(FakeOfflineNearbyService());
  Zap.put<NearbyNativeTransportService>(FakeNearbyNativeTransportService());
  Zap.put<SendTargetPreferencesService>(
      SendTargetPreferencesService(storage: storage));
  Zap.put<RemoteShareWorkflow>(FakeRemoteShareWorkflow());
  Zap.put<FriendShareWorkflow>(FakeFriendShareWorkflow());
  Zap.put<HistoryFeatureState>(FakeHistoryFeatureState());
  Zap.put<HistoryService>(FakeHistoryService());
  Zap.put<TransferHistoryMetadataService>(FakeTransferHistoryMetadataService());
  Zap.put<MainShellState>(MainShellState());
  Zap.put<LanDirectTransportService>(FakeLanDirectTransportService());
  Zap.put<WebRTCManager>(FakeWebRTCManager());
  Zap.put<TransferSessionService>(FakeTransferSessionService());
  Zap.put<TransferSessionReservationService>(
      FakeTransferSessionReservationService());
  Zap.put<TransferTransportOverrideService>(
      FakeTransferTransportOverrideService());
  Zap.put<TransferFeatureFlagsService>(FakeTransferFeatureFlagsService());
  Zap.put<ReceivePreferencesService>(FakeReceivePreferencesService());
  Zap.put<AppUpdateService>(FakeAppUpdateService());
  Zap.put<SecureStorageService>(SecureStorageService());
  Zap.put<SensitiveDataCipherService>(SensitiveDataCipherService());
  Zap.put<EncryptedLocalStorageService>(EncryptedLocalStorageService());
  Zap.put<sys.SystemNoticeService>(FakeSystemNoticeService());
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
      home: child,
    ),
  );
}
