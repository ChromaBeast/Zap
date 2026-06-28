import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:zap/app/bootstrap/bootstrap.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/shared/utils/capability_detector.dart';

Future<void> main() async {
  runZonedGuarded(() async {
    await bootstrapAppApp();
  }, (error, stack) {
    if (CapabilityDetector.hasFirebaseCrashlyticsSupport() && Firebase.apps.isNotEmpty) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    }
    Zap.log('Uncaught zone error: $error', error: error, stackTrace: stack);
  });
}
