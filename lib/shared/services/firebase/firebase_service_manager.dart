import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/firebase_options.dart';

import '../../utils/capability_detector.dart';
import '../../utils/platform_detector.dart';

const bool _enableDebugAppCheck = bool.fromEnvironment(
  'UNISHARE_ENABLE_DEBUG_APP_CHECK',
  defaultValue: false,
);

/// Manages Firebase service initialization with platform-specific configuration.
///
/// This service handles:
/// - Platform-specific Firebase initialization
/// - App Check initialization for supported platforms (Android, iOS, macOS)
/// - RTDB persistence configuration for mobile platforms
/// - Graceful error handling for initialization failures
class FirebaseServiceManager {
  static bool _isInitialized = false;

  /// Initializes Firebase services with platform-specific configuration.
  ///
  /// This method should be called once during app startup, before any
  /// Firebase services are used.
  ///
  /// Returns true if initialization was successful, false otherwise.
  /// Throws no exceptions - all errors are caught and logged.
  Future<bool> initialize() async {
    try {
      // On hot restart the Dart VM resets statics but the native Firebase
      // instance stays alive. Guard with Firebase.apps to avoid double-init.
      final alreadyInitialized = Firebase.apps.isNotEmpty;

      if (!alreadyInitialized) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
        Zap.log('Firebase initialized successfully');
      } else {
        Zap.log('Firebase already initialized (hot restart)');
      }

      // App Check — safe to call multiple times (idempotent)
      if (CapabilityDetector.hasFirebaseAppCheckSupport()) {
        await _initializeAppCheck();
      } else {
        Zap.log('Firebase App Check not supported on this platform');
      }

      // Persistence must be set before any RTDB usage — skip if already live
      if (!alreadyInitialized &&
          CapabilityDetector.hasFirebasePersistenceSupport()) {
        await _enableDatabasePersistence();
      } else if (alreadyInitialized) {
        Zap.log(
            'Firebase RTDB persistence skipped (native instance already live)');
      } else {
        Zap.log('Firebase RTDB persistence not supported on this platform');
      }

      _isInitialized = true;
      return true;
    } catch (e, stackTrace) {
      Zap.log('Firebase initialization error: $e');
      Zap.log('Stack trace: $stackTrace');
      return false;
    }
  }

  /// Initializes Firebase App Check for security.
  ///
  /// App Check is only supported on Android, iOS, and macOS platforms.
  /// Uses debug provider in debug mode, production providers otherwise.
  Future<void> _initializeAppCheck() async {
    if (kDebugMode && !_enableDebugAppCheck) {
      Zap.log(
        'Firebase App Check skipped in debug. Set '
        '--dart-define=UNISHARE_ENABLE_DEBUG_APP_CHECK=true to test it.',
      );
      return;
    }

    try {
      final androidProvider =
          kDebugMode ? AndroidProvider.debug : AndroidProvider.playIntegrity;
      final appleProvider =
          kDebugMode ? AppleProvider.debug : AppleProvider.appAttest;
      Zap.log(
        'Firebase App Check activation mode: '
        'debug=$kDebugMode, android=$androidProvider, apple=$appleProvider',
      );
      await FirebaseAppCheck.instance.activate(
        // Default provider for Android is Play Integrity
        // ignore: deprecated_member_use
        androidProvider: androidProvider,
        // Default provider for iOS/macOS is DeviceCheck or AppAttest
        // ignore: deprecated_member_use
        appleProvider: appleProvider,
      );
      Zap.log('Firebase App Check activated successfully');
    } catch (e, stackTrace) {
      Zap.log('Firebase App Check activation error: $e');
      Zap.log('Stack trace: $stackTrace');
      // Non-fatal error - app can continue without App Check
    }
  }

  /// Enables Firebase Realtime Database persistence for offline support.
  ///
  /// Persistence is only supported on Android and iOS platforms.
  /// Must be called BEFORE any other RTDB usage.
  Future<void> _enableDatabasePersistence() async {
    if (PlatformDetector.isAndroid) {
      Zap.log('Firebase RTDB persistence is configured natively on Android');
      return;
    }

    try {
      FirebaseDatabase.instance.setPersistenceEnabled(true);
      Zap.log('Firebase RTDB persistence enabled successfully');
    } catch (e) {
      // This error is expected on hot restart when Firebase is already initialized
      Zap.log(
          'Firebase RTDB persistence error (safe to ignore on hot restart): $e');
      // Non-fatal error - app can continue without persistence
    }
  }

  /// Returns true if Firebase has been successfully initialized.
  bool get isInitialized => _isInitialized;

  /// Resets the initialization state (primarily for testing purposes).
  static void resetForTesting() {
    _isInitialized = false;
  }
}
