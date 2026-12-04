import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/providers/session_providers.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/app_shell/screens/home_screen.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/screens/friends_screen.dart';
import 'package:zap/features/profile/screens/settings_screen.dart';
import 'package:zap/features/transfers/history/screens/history_screen.dart';
import 'package:zap/features/transfers/qr_share/screens/show_qr_screen.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/zap.dart';

import '../features/app_shell/screens/main_screen_rendering_test.dart';
import 'screen_preview_fixtures.dart';
import 'screen_preview_scripts.dart';

/// A made-up account, so the store images carry no real profile details.
class _StoreUser extends FakeUser {
  @override
  String get displayName => 'Maya Kapoor';
  @override
  String get email => 'maya@zap.app';
}

class _StoreAuth extends FakeAuthService {
  @override
  fb.User? get currentUser => _StoreUser();
  @override
  fb.User? get user => _StoreUser();
}

/// A realistic device id, so the My code card shows a plausible short code.
class _StoreDevice extends FakeDeviceService {
  @override
  String? get currentDeviceId => 'k7q2m9xd4f';
}

/// Renders the Play Store captures in the Eclipse theme at 1080x2339 and
/// writes them to `$STORE_CAPTURE_DIR`; skipped unless that is set. Then run
/// `python scripts/render_play_store_screenshots.py` to frame them.
void main() {
  final outDir = Platform.environment['STORE_CAPTURE_DIR'];
  // Capture name, base screen and the preview script that opens a sheet.
  final captures = <(String, Widget Function(), String?)>[
    ('store-home', () => const HomeScreen(), null),
    ('store-share', () => const HomeScreen(), 'home_quick_actions'),
    ('store-friends', () => const FriendsScreen(), null),
    ('store-history', () => const HistoryScreen(), null),
    ('store-my-code', () => const ShowQrScreen(), null),
    ('store-theme', () => const SettingsScreen(), 'profile_theme'),
  ];

  for (final (name, screen, script) in captures) {
    testWidgets(name, (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      // A Pixel-sized layout, written out at 1080 pixels wide.
      tester.view.physicalSize = const Size(411, 890);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // The theme follows the device until picked, so this selects Eclipse.
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await tester.runAsync(() async {
        await setupFakes();
        await loadPreviewData();
        Zap.put<AuthService>(_StoreAuth());
        Zap.put<DeviceService>(_StoreDevice());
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
      void drain() {
        Object? error;
        while ((error = tester.takeException()) != null) {
          debugPrint('STORE $name: ${error.toString().split('\n').first}');
        }
      }

      final key = GlobalKey();
      await tester.pumpWidget(RepaintBoundary(
        key: key,
        child: ProviderScope(
          overrides: [
            appShellServicesProvider.overrideWith((ref) {}),
            authenticatedSessionServicesProvider.overrideWith((ref) {}),
            transferWorkflowWarmupServiceProvider
                .overrideWith((ref) => FakeTransferWorkflowWarmupService()),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.darkTheme,
            // Room for the Android status and navigation bars, left blank.
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                  padding: const EdgeInsets.only(top: 28, bottom: 16)),
              child: child!,
            ),
            home: screen(),
          ),
        ),
      ));
      drain();
      for (var i = 0; i < 10; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)));
        await tester.pump(const Duration(milliseconds: 400));
        drain();
      }
      if (script != null) {
        await previewScripts[script]!(tester);
        drain();
      }
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 1080 / 411);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        final file = File('$outDir/$name.png');
        await file.create(recursive: true);
        await file.writeAsBytes(bytes!.buffer.asUint8List());
      });
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 10));
      drain();
      debugDefaultTargetPlatformOverride = null;
    }, skip: outDir == null);
  }
}
