import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/providers/session_providers.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/app_shell/controllers/main_shell_state.dart';
import 'package:zap/features/app_shell/screens/home_screen.dart';
import 'package:zap/features/app_shell/screens/main_screen.dart';
import 'package:zap/features/app_shell/screens/notifications_screen.dart';
import 'package:zap/features/auth/screens/login_screen.dart';
import 'package:zap/features/auth/controllers/auth_update_gate_state.dart';
import 'package:zap/features/auth/screens/auth_update_gate_screen.dart';
import 'package:zap/features/auth/screens/forgot_password_screen.dart';
import 'package:zap/features/auth/screens/signup_screen.dart';
import 'package:zap/features/auth/screens/verify_email_screen.dart';
import 'package:zap/features/auth/services/account_handle_service.dart';
import 'package:zap/features/friends/screens/add_friend_screen.dart';
import 'package:zap/features/profile/screens/account_data_screen.dart';
import 'package:zap/features/profile/screens/privacy_policy_screen.dart';
import 'package:zap/features/profile/services/privacy_policy_fallback.dart';
import 'package:zap/features/profile/services/privacy_policy_repository.dart';
import 'package:zap/features/transfers/file_selection/screens/file_selection_screen.dart';
import 'package:zap/features/transfers/qr_share/screens/scan_screen.dart';
import 'package:zap/features/transfers/qr_share/screens/show_qr_screen.dart';
import 'package:zap/features/friends/screens/friends_screen.dart';
import 'package:zap/features/onboarding/screens/onboarding_screen.dart';
import 'package:zap/features/profile/screens/profile_screen.dart';
import 'package:zap/features/profile/screens/settings_screen.dart';
import 'package:zap/features/profile/screens/setup_checklist_screen.dart';
import 'package:zap/features/transfers/history/screens/history_screen.dart';

import '../features/app_shell/screens/main_screen_rendering_test.dart';
import 'screen_preview_fixtures.dart';
import 'screen_preview_scripts.dart';
import 'package:go_router/go_router.dart';
import 'package:zap/shared/state/zap.dart';

Widget wrapWithTheme(Widget? child,
        {GoRouter? router, bool navigatorKey = false}) =>
    ProviderScope(
      overrides: [
        appShellServicesProvider.overrideWith((ref) {}),
        authenticatedSessionServicesProvider.overrideWith((ref) {}),
        transferWorkflowWarmupServiceProvider
            .overrideWith((ref) => FakeTransferWorkflowWarmupService()),
      ],
      child: router != null
          ? MaterialApp.router(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              routerConfig: router,
              builder: _iosInset,
            )
          : MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              navigatorKey: navigatorKey ? appRootNavigatorKey : null,
              // iOS status bar and home indicator, as in the Figma frames.
              builder: _iosInset,
              home: child,
            ),
    );

Widget _iosInset(BuildContext context, Widget? child) => _desktop != null
    ? child!
    : MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(padding: const EdgeInsets.only(top: 47, bottom: 34)),
        child: child!,
      );

/// `SCREEN_PREVIEW_PLATFORM=macos|windows` renders the desktop app instead,
/// at `SCREEN_PREVIEW_SIZE` (default 1280x800), with Home, Friends and
/// History shown inside the real main shell and sidebar. Without it the
/// phone output is unchanged.
final TargetPlatform? _desktop =
    switch (Platform.environment['SCREEN_PREVIEW_PLATFORM']) {
  'macos' => TargetPlatform.macOS,
  'windows' => TargetPlatform.windows,
  _ => null,
};

Size get _previewSize {
  if (_desktop == null) return const Size(390, 844);
  final raw = Platform.environment['SCREEN_PREVIEW_SIZE'] ?? '1280x800';
  final parts = raw.split('x').map(double.parse).toList();
  return Size(parts[0], parts[1]);
}

/// On desktop these pages live in the main shell; the value is the tab.
const _shellTab = {
  'home': 0,
  'home_loading': 0,
  'home_quick_actions': 0,
  'send_text_or_link': 0,
  'home_first_run': 0,
  'friends': 1,
  'friends_requests': 1,
  'friends_empty': 1,
  'friends_details': 1,
  'friends_block_confirm': 1,
  'history': 2,
  'history_empty': 2,
  'history_select': 2,
  'history_delete_confirm': 2,
  'history_open_with': 2,
  'history_receipt': 2,
};

/// Renders screens at the Figma frame size (390x844) and writes PNGs to
/// `$SCREEN_PREVIEW_DIR`, so they can be compared with the design. Skipped
/// unless that variable is set.
void main() {
  final outDir = Platform.environment['SCREEN_PREVIEW_DIR'];
  final screens = <String, Widget Function()>{
    'auth_sign_in': () => const LoginScreen(),
    'auth_sign_in_error': () => const LoginScreen(),
    'auth_create_account': () =>
        SignupScreen(handleService: _PreviewHandleService()),
    'auth_reset_password': () => const ForgotPasswordScreen(),
    'auth_verify_email': () => const VerifyEmailScreen(),
    'auth_update_gate': () => const AuthUpdateGateScreen(
            state: AuthUpdateGateState(
          isBlockingUpdate: true,
          isChecking: false,
          currentVersionLabel: '1.0.51',
          title: 'Update available',
          message: 'Install the latest version to continue sharing files.',
          primaryActionLabel: 'Download update',
          canDismiss: false,
        )),
    'onboarding_1': () => const OnboardingScreen(),
    'onboarding_2': () => const OnboardingScreen(),
    'onboarding_3': () => const OnboardingScreen(),
    'onboarding_4': () => const OnboardingScreen(),
    'home': () => const HomeScreen(),
    'home_loading': () => const HomeScreen(),
    'home_quick_actions': () => const HomeScreen(),
    'send_text_or_link': () => const HomeScreen(),
    'notifications': () => const NotificationsScreen(),
    'send_select_files': () => const FileSelectionScreen(),
    'receive_show_qr': () => const ShowQrScreen(),
    'receive_scan_qr': () => const ScanScreen(),
    'home_first_run': () => const HomeScreen(),
    'history': () => const HistoryScreen(),
    'history_empty': () => const HistoryScreen(),
    'history_select': () => const HistoryScreen(),
    'history_delete_confirm': () => const HistoryScreen(),
    'history_open_with': () => const HistoryScreen(),
    'history_receipt': () => const HistoryScreen(),
    'history_file_details': () => const SizedBox.shrink(),
    'history_file_preview': () => const SizedBox.shrink(),
    'friends': () => const FriendsScreen(),
    'friends_requests': () => const FriendsScreen(),
    'friends_empty': () => const FriendsScreen(),
    'friends_details': () => const FriendsScreen(),
    'friends_block_confirm': () => const FriendsScreen(),
    'friends_find_people': () => const AddFriendScreen(),
    'profile': () => const ProfileScreen(),
    'profile_edit_profile': () => const ProfileScreen(),
    'profile_log_out_confirm': () => const ProfileScreen(),
    'profile_connection_routing': () => const SettingsScreen(),
    'profile_theme': () => const SettingsScreen(),
    'receive_verify_nearby': () => const ScanScreen(),
    'settings': () => const SettingsScreen(),
    'setup_checklist': () => const SetupChecklistScreen(),
    'account_data': () => const AccountDataScreen(),
    'privacy_policy': () => PrivacyPolicyScreen(repository: _OfflinePolicy()),
  };

  /// Screens shown before any data exists (Figma's empty and first-run frames).
  const withoutData = {'home_first_run', 'history_empty', 'friends_empty'};

  /// Pages of the onboarding pager to swipe to before capturing.
  const onboardingStep = {
    'onboarding_2': 1,
    'onboarding_3': 2,
    'onboarding_4': 3,
  };

  for (final entry in screens.entries) {
    testWidgets('preview ${entry.key}', (tester) async {
      debugDefaultTargetPlatformOverride = _desktop ?? TargetPlatform.iOS;
      tester.view.physicalSize = _previewSize;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() async {
        await setupFakes();
        if (!withoutData.contains(entry.key)) await loadPreviewData();
        // Every family the app bundles, including package icon fonts.
        final manifest =
            jsonDecode(await rootBundle.loadString('FontManifest.json'))
                as List;
        for (final family in manifest.cast<Map<String, dynamic>>()) {
          final loader = FontLoader(family['family'] as String);
          for (final font in (family['fonts'] as List).cast<Map>()) {
            loader.addFont(rootBundle.load(font['asset'] as String));
          }
          await loader.load();
        }
      });
      final key = GlobalKey();
      // Debug assertions and missing fakes must not stop the preview; they
      // are printed so they can be read as findings.
      void drain() {
        Object? error;
        while ((error = tester.takeException()) != null) {
          debugPrint(
              'PREVIEW ${entry.key}: ${error.toString().split('\n').first}');
        }
      }

      final routed = entry.key.startsWith('history_file_');
      final router = routed ? previewRouter(entry.key) : null;
      await tester.pumpWidget(RepaintBoundary(
        key: key,
        child: wrapWithTheme(
            _desktop != null && _shellTab.containsKey(entry.key)
                ? const MainScreen()
                : entry.value(),
            router: router,
            // Zap.dialog and Zap.bottomSheet navigate through the root key.
            navigatorKey: const {
              'history_open_with',
              'history_delete_confirm',
              'friends_block_confirm',
              'profile_log_out_confirm',
              'history_receipt',
              'receive_verify_nearby',
            }.contains(entry.key)),
      ));
      drain();
      final tab = _desktop == null ? null : _shellTab[entry.key];
      if (tab != null && Zap.isRegistered<MainShellState>()) {
        Zap.find<MainShellState>().changeIndex(tab);
      }
      if (routed) {
        await Zap.toNamed('/file', arguments: previewHistory().first);
      }
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)));
      final waits = entry.key == 'home_loading' ? 2 : 8;
      for (var i = 0; i < waits; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)));
        await tester.pump(const Duration(milliseconds: 400));
        drain();
      }
      final script = previewScripts[entry.key];
      if (script != null) {
        await script(tester);
        drain();
      }
      if (entry.key == 'friends_requests') {
        await tester.tap(find.textContaining('Received').first);
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump(const Duration(milliseconds: 600));
        drain();
      }
      for (var i = 0; i < (onboardingStep[entry.key] ?? 0); i++) {
        await tester.drag(
            find.byType(PageView), Offset(-_previewSize.width, 0));
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump(const Duration(milliseconds: 600));
        drain();
      }
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage();
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        final file = File('$outDir/${entry.key}.png');
        await file.create(recursive: true);
        await file.writeAsBytes(bytes!.buffer.asUint8List());
      });
      drain();
      // Release the shared navigator key before the next screen mounts.
      await tester.pumpWidget(const SizedBox.shrink());
      // Let timers started while the screen loaded run out.
      await tester.pump(const Duration(seconds: 10));
      drain();
      // The binding checks this before tear-downs run.
      debugDefaultTargetPlatformOverride = null;
    }, skip: outDir == null);
  }
}

class _OfflinePolicy extends Fake implements PrivacyPolicyRepository {
  @override
  String getLocalMarkdown() => PrivacyPolicyFallback.markdown;
  @override
  Future<String> fetchLatestMarkdown(
          {Duration timeout = const Duration(seconds: 5),
          bool force = false}) async =>
      getLocalMarkdown();
}

/// The preview has no Firebase app; the default service reaches for one.
class _PreviewHandleService implements AccountHandleOperations {
  @override
  Future<bool> isAvailable(String handle) async => true;

  @override
  Future<String> claim({
    required String handle,
    String? displayName,
    bool? handleSearchEnabled,
  }) async =>
      handle;

  @override
  Future<String?> currentHandle() async => null;
}
