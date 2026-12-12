import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:zap/app/bootstrap/bootstrap.dart';
import 'package:zap/shared/services/system/error/desktop_error_log_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/capability_detector.dart';

Future<void> main() async {
  runZonedGuarded(() async {
    await bootstrapZapApp();
  }, (error, stack) {
    // Zone-guarded errors bypass the FlutterError/PlatformDispatcher handlers,
    // so persist them to the desktop log file explicitly (no-op off desktop).
    DesktopErrorLog.recordUncaught(error, stack);
    if (CapabilityDetector.hasFirebaseCrashlyticsSupport() &&
        Firebase.apps.isNotEmpty) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    }
    Zap.log('Uncaught zone error: $error', error: error, stackTrace: stack);
  });
}
