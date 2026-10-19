import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:zap/firebase_options.dart';

/// iOS and macOS use the same registered Apple app and bundle identifier.
/// Keep this selection outside the generated FlutterFire configuration.
FirebaseOptions firebasePlatformOptions() {
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.macOS) {
    return DefaultFirebaseOptions.isDev
        ? DefaultFirebaseOptions.iosDev
        : DefaultFirebaseOptions.iosProd;
  }
  return DefaultFirebaseOptions.currentPlatform;
}
