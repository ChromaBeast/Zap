import 'package:zap/l10n/app_copy.dart';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:get_storage/get_storage.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:zap/app/bootstrap/zap_app.dart';
import 'package:zap/app/bootstrap/desktop_updates.dart';
import 'package:zap/shared/services/firebase/firebase_service_manager.dart';
import 'package:zap/shared/services/system/app_update/desktop_update_service.dart';
import 'package:zap/shared/services/system/error/desktop_error_log_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/capability_detector.dart';
import 'package:zap/app/background/background_service_initializer.dart';
import 'package:zap/shared/services/device/foreground_service_manager.dart';
import 'package:zap/shared/services/system/desktop/desktop_integration_service.dart';
import 'package:zap/shared/services/system/analytics/analytics_service.dart';
import 'package:zap/shared/services/system/analytics/telemetry_consent.dart';
import 'package:zap/shared/widgets/feedback/launch_splash.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

Future<void> bootstrapZapApp() async {
  final startupStopwatch = Stopwatch()..start();
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();

  await _installErrorHandlers();

  // Firebase does not read GetStorage, so it starts before the storage read
  // instead of waiting behind it; it is the slowest step before runApp.
  final firebaseManager = FirebaseServiceManager();
  final firebaseReady = firebaseManager.initialize();
  // The splash lockup decodes meanwhile, so Flutter's first frame draws the
  // same picture as the native launch screen rather than one without it.
  final splashLockupReady = LaunchSplash.precache();

  await GetStorage.init();

  // These only depend on GetStorage, so run them concurrently.
  final results = await Future.wait<Object?>([
    splashLockupReady,
    if (AppPlatform.isWindows)
      Zap.put(DesktopIntegrationService(), permanent: true).initialize(),
    ForegroundServiceManager.initialize(),
    firebaseReady,
    configureDesktopUpdates(),
  ]);
  final firebaseInitialized = results[results.length - 2] as bool;
  final desktopUpdates = results.last as DesktopUpdateService?;
  if (!firebaseInitialized) {
    debugPrint('WARNING: Firebase initialization failed');
  }
  Zap.put(AnalyticsService(), permanent: true);
  // Opt-in: unset consent disables Analytics, Crashlytics and Performance.
  unawaited(TelemetryConsent.apply());

  final preRunMs = startupStopwatch.elapsedMilliseconds;
  Zap.log('Startup: pre-run initialization completed in ${preRunMs}ms');

  runApp(
    const ProviderScope(
      child: ZapApp(),
    ),
  );
  WidgetsBinding.instance.addPostFrameCallback((_) {
    startupStopwatch.stop();
    unawaited(AnalyticsService.to.logStartupTiming(
      preRunMs: preRunMs,
      firstFrameMs: startupStopwatch.elapsedMilliseconds,
    ));
    unawaited(desktopUpdates?.start());
    unawaited(initBackgroundTransferService());
  });
}

bool get _crashlyticsReady =>
    CapabilityDetector.hasFirebaseCrashlyticsSupport() &&
    Firebase.apps.isNotEmpty;

/// Reports framework and platform errors to Crashlytics (when available) and
/// the desktop error log, and shows [_ErrorScreen] in place of a widget that
/// failed to build.
Future<void> _installErrorHandlers() async {
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    if (_crashlyticsReady) {
      FirebaseCrashlytics.instance.recordFlutterError(details);
    }
  };

  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    if (_crashlyticsReady) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    }
    return true;
  };

  // Desktop-only rotating local error log. Installed AFTER the handlers above
  // so they are captured as the chained "prior" handlers; appends to
  // zap-error.log first, then delegates to them. No-op on web/mobile.
  await DesktopErrorLog.ensureInitialized();

  ErrorWidget.builder = (FlutterErrorDetails details) {
    if (_crashlyticsReady) {
      FirebaseCrashlytics.instance.recordFlutterError(details);
    }
    return _ErrorScreen(details: details);
  };
}

/// Graceful stand-in for a widget that threw while building.
class _ErrorScreen extends StatelessWidget {
  const _ErrorScreen({required this.details});

  final FlutterErrorDetails details;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(LucideIcons.circle_exclamation_point,
                    color: Colors.redAccent, size: 64),
                const SizedBox(height: 16),
                Text(
                  AppCopy.text('ui76fc465e'),
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  kDebugMode
                      ? details.exceptionAsString()
                      : AppCopy.text('ui5dd76094'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
