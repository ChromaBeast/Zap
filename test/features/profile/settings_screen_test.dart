import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/providers/session_providers.dart';
import 'package:zap/app/theme/theme_settings_state.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/profile/controllers/profile_feature_state.dart';
import 'package:zap/features/profile/screens/profile_screen.dart';
import 'package:zap/features/profile/screens/settings_screen.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/shared/services/system/feedback/feedback_sound_service.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/shared/state/zap.dart';
import '../../shared/get_storage_test_support.dart';
import '../../shared/responsive_screen_test_support.dart';

class _FakePermissionService extends AppResource implements PermissionService {
  @override
  Future<NotificationPermissionState> getNotificationPermissionState() async =>
      NotificationPermissionState.granted;

  @override
  Future<bool> isStoragePermissionGranted() async => true;

  @override
  Future<bool> isCameraPermissionGranted() async => true;

  @override
  Future<bool> isLocationPermissionGranted() async => true;

  @override
  Future<bool> isNotificationPermissionGranted() async => true;

  @override
  Future<bool> openSystemSettings() async => true;

  @override
  Future<bool> requestStoragePermissions() async => true;

  @override
  Future<bool> requestCameraPermission() async => true;

  @override
  Future<bool> requestLocationPermission() async => true;

  @override
  Future<bool> requestNotificationPermission() async => true;

  @override
  Future<bool> shouldShowCustomRationale() async => false;
}

class _FakeReceivePreferencesService extends AppResource
    implements ReceivePreferencesService {
  @override
  String? get defaultDirectory => '/downloads';

  @override
  Future<String> initialDirectory() async => '/downloads';

  @override
  DuplicateNamePolicy get duplicatePolicy => DuplicateNamePolicy.rename;

  @override
  bool get silentReceiveTrusted => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuthService extends AppResource implements AuthService {
  @override
  User? get user => null;

  @override
  User? get currentUser => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeProfileState extends AppFeatureState implements ProfileFeatureState {
  @override
  final totalFiles = 5.signal;

  @override
  final videoBytes = (12 * 1024 * 1024).signal;

  @override
  final imageBytes = (6 * 1024 * 1024).signal;

  @override
  final documentBytes = (2 * 1024 * 1024).signal;

  @override
  int get totalBytes => 1024 * 1024 * 20;

  @override
  int get friendCount => 3;

  @override
  int get deviceCount => 2;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() async {
    Zap.reset();
    Zap.testMode = true;
    final storage = await initTestStorage('settings_screen_test');
    Zap.put<GetStorage>(storage);
    Zap.put<PermissionService>(_FakePermissionService());
    Zap.put<NotificationService>(NotificationService(
      storage: storage,
      skipPlatformInitializationForTesting: true,
    ));
    Zap.put<ReceivePreferencesService>(_FakeReceivePreferencesService());
    Zap.put<FeedbackSettingsState>(FeedbackSettingsState(storage: storage));
    Zap.put<AuthService>(_FakeAuthService());
    Zap.put<ThemeSettingsState>(ThemeSettingsState(storage: storage));
    Zap.put<ProfileFeatureState>(_FakeProfileState());
  });

  tearDown(() {
    Zap.reset();
  });

  Widget wrap(Widget child) {
    return ProviderScope(
      overrides: [
        receivePreferencesServiceProvider
            .overrideWithValue(_FakeReceivePreferencesService()),
        profileStateProvider.overrideWithValue(_FakeProfileState()),
      ],
      child: MaterialApp(
        home: child,
      ),
    );
  }

  for (final page in [const SettingsScreen(), const ProfileScreen()]) {
    testWidgets('${page.runtimeType} adapts to desktop sizes and text',
        (tester) async {
      await checkResponsiveScreen(tester, page: page, wrap: wrap);
    });
  }

  testWidgets('SettingsScreen renders all consolidated sections without errors',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(wrap(const SettingsScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(tester.takeException(), isNull);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('TRANSFERS'), findsOneWidget);
    expect(find.text('CONNECTION'), findsOneWidget);
    expect(find.text('APPEARANCE'), findsOneWidget);
    expect(find.text('NOTIFICATIONS'), findsOneWidget);
    expect(find.text('PRIVACY & DISCOVERY'), findsOneWidget);
    expect(find.text('ACCOUNT & SECURITY'), findsOneWidget);
    expect(find.text('SETUP'), findsOneWidget);
    expect(find.text('SUPPORT & ABOUT'), findsOneWidget);
  });

  testWidgets('ProfileScreen renders focused view with single settings entry',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(wrap(const ProfileScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(tester.takeException(), isNull);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.byTooltip('Settings'), findsOneWidget);
    expect(find.text('Log out'), findsOneWidget);
  });
}
