import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';
import 'package:zap/shared/state/zap.dart';

import '../../utils/capability_detector.dart';

/// Activates Firebase App Check on supported (mobile) platforms.
///
/// Release builds attest with Play Integrity (Android) and App Attest with a
/// DeviceCheck fallback (iOS). Debug builds use the debug providers; register
/// the debug token printed in the native log in the Firebase console.
///
/// Windows, macOS and web are skipped: they have no production attestation
/// provider here, so enforcement must tolerate tokenless desktop clients.
/// Failures are non-fatal so the app keeps working while App Check is in
/// monitor mode.
Future<void> activateFirebaseAppCheck({
  FirebaseAppCheck? appCheck,
  bool? isSupported,
  bool? isDebug,
}) async {
  final supported =
      isSupported ?? CapabilityDetector.hasFirebaseAppCheckSupport();
  if (!supported) {
    Zap.log('Firebase App Check not supported on this platform');
    return;
  }
  final debug = isDebug ?? kDebugMode;
  try {
    await (appCheck ?? FirebaseAppCheck.instance).activate(
      providerAndroid: debug
          ? const AndroidDebugProvider()
          : const AndroidPlayIntegrityProvider(),
      providerApple: debug
          ? const AppleDebugProvider()
          : const AppleAppAttestWithDeviceCheckFallbackProvider(),
    );
    Zap.log('Firebase App Check activated (debug: $debug)');
  } catch (e) {
    Zap.log('Firebase App Check activation failed (non-fatal): $e');
  }
}
