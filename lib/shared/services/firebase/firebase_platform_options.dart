import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:zap/firebase_options.dart';

/// iOS and macOS use the same registered Apple app and bundle identifier.
/// Keep this selection outside the generated FlutterFire configuration.
FirebaseOptions firebasePlatformOptions() {
  if (kIsWeb) return firebaseWebOptions();
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.macOS) {
    return DefaultFirebaseOptions.isDev
        ? DefaultFirebaseOptions.iosDev
        : DefaultFirebaseOptions.iosProd;
  }
  return DefaultFirebaseOptions.currentPlatform;
}

/// Public Firebase web app configuration supplied at build time.
/// Native FlutterFire options remain in the generated configuration.
FirebaseOptions firebaseWebOptions({Map<String, String>? environment}) {
  final values = environment ??
      const {
        'FIREBASE_WEB_API_KEY': String.fromEnvironment('FIREBASE_WEB_API_KEY'),
        'FIREBASE_WEB_APP_ID': String.fromEnvironment('FIREBASE_WEB_APP_ID'),
        'FIREBASE_WEB_MESSAGING_SENDER_ID':
            String.fromEnvironment('FIREBASE_WEB_MESSAGING_SENDER_ID'),
        'FIREBASE_WEB_PROJECT_ID':
            String.fromEnvironment('FIREBASE_WEB_PROJECT_ID'),
        'FIREBASE_WEB_AUTH_DOMAIN':
            String.fromEnvironment('FIREBASE_WEB_AUTH_DOMAIN'),
        'FIREBASE_WEB_DATABASE_URL':
            String.fromEnvironment('FIREBASE_WEB_DATABASE_URL'),
        'FIREBASE_WEB_STORAGE_BUCKET':
            String.fromEnvironment('FIREBASE_WEB_STORAGE_BUCKET'),
        'FIREBASE_WEB_MEASUREMENT_ID':
            String.fromEnvironment('FIREBASE_WEB_MEASUREMENT_ID'),
      };
  const requiredKeys = [
    'FIREBASE_WEB_API_KEY',
    'FIREBASE_WEB_APP_ID',
    'FIREBASE_WEB_MESSAGING_SENDER_ID',
    'FIREBASE_WEB_PROJECT_ID',
    'FIREBASE_WEB_AUTH_DOMAIN',
    'FIREBASE_WEB_DATABASE_URL',
  ];
  final missing =
      requiredKeys.where((key) => (values[key] ?? '').trim().isEmpty).toList();
  if (missing.isNotEmpty) {
    throw StateError('Firebase web configuration is missing: '
        '${missing.join(', ')}. Supply --dart-define-from-file as described '
        'in docs/web_build.md.');
  }
  String? optional(String key) {
    final value = values[key]?.trim();
    return value == null || value.isEmpty ? null : value;
  }

  return FirebaseOptions(
    apiKey: values['FIREBASE_WEB_API_KEY']!,
    appId: values['FIREBASE_WEB_APP_ID']!,
    messagingSenderId: values['FIREBASE_WEB_MESSAGING_SENDER_ID']!,
    projectId: values['FIREBASE_WEB_PROJECT_ID']!,
    authDomain: values['FIREBASE_WEB_AUTH_DOMAIN']!,
    databaseURL: values['FIREBASE_WEB_DATABASE_URL']!,
    storageBucket: optional('FIREBASE_WEB_STORAGE_BUCKET'),
    measurementId: optional('FIREBASE_WEB_MEASUREMENT_ID'),
  );
}
