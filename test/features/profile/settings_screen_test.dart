import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/providers/session_providers.dart';
import 'package:zap/app/theme/app_theme.dart';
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
  int get trustedFriendCount => 0;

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

  Future<void> pumpSettings(WidgetTester tester, {ThemeData? theme}) async {
    // Phone width (one pane), tall enough that the list builds every group.
    tester.view.physicalSize = const Size(600, 4800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(ProviderScope(
      overrides: [
        receivePreferencesServiceProvider
            .overrideWithValue(_FakeReceivePreferencesService()),
        profileStateProvider.overrideWithValue(_FakeProfileState()),
      ],
      child: MaterialApp(theme: theme, home: const SettingsScreen()),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  }

  const sectionOrder = [
    'TRANSFERS',
    'PRIVACY',
    'APPEARANCE',
    'ACCOUNT & HELP',
  ];

  // Each group's rows, in order. Every row from the old eight sections is
  // still here: the regrouping removes no setting. Notifications is the last
  // row of the Transfers card and opens the notification sheet.
  const rowsBySection = {
    'TRANSFERS': [
      'Default save location',
      'Duplicate handling',
      'Auto-accept from Friends',
      'Advanced connection settings',
      'Notifications',
    ],
    'PRIVACY': ['Privacy & Discovery', 'Help us improve the product'],
    'APPEARANCE': ['Theme', 'Language'],
    'ACCOUNT & HELP': [
      'Run setup checklist',
      'Contact support',
      'Privacy policy',
      'Report an issue',
      'About Zap',
      'Account data & export',
    ],
  };

  double top(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  testWidgets('SettingsScreen shows four groups in order with every row',
      (tester) async {
    await pumpSettings(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Settings'), findsOneWidget);
    for (final title in sectionOrder) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
    for (final old in [
      'NOTIFICATIONS',
      'CONNECTION',
      'PRIVACY & DISCOVERY',
      'ACCOUNT & SECURITY',
      'SETUP',
      'SUPPORT & ABOUT',
    ]) {
      expect(find.text(old), findsNothing, reason: old);
    }
    for (var i = 1; i < sectionOrder.length; i++) {
      expect(top(tester, sectionOrder[i - 1]),
          lessThan(top(tester, sectionOrder[i])));
    }
    for (var i = 0; i < sectionOrder.length; i++) {
      final section = sectionOrder[i];
      final next = i + 1 < sectionOrder.length ? sectionOrder[i + 1] : null;
      var previous = top(tester, section);
      for (final row in rowsBySection[section]!) {
        expect(find.text(row), findsOneWidget, reason: row);
        final rowTop = top(tester, row);
        expect(rowTop, greaterThan(previous), reason: '$row follows $section');
        if (next != null) {
          expect(rowTop, lessThan(top(tester, next)),
              reason: '$row in $section');
        }
        previous = rowTop;
      }
    }
  });

  for (final entry in {
    'light': AppTheme.lightTheme,
    'dark': AppTheme.darkTheme,
  }.entries) {
    testWidgets('SettingsScreen renders in the ${entry.key} theme',
        (tester) async {
      await pumpSettings(tester, theme: entry.value);
      expect(tester.takeException(), isNull);
      for (final title in sectionOrder) {
        expect(find.text(title), findsOneWidget, reason: title);
      }
    });
  }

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
