import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:zap/app/bootstrap/firebase_emulator.dart';
import 'package:zap/shared/state/zap.dart';
import 'firebase_app_check_setup.dart';
import 'firebase_platform_options.dart';

import '../../utils/capability_detector.dart';
import '../../utils/platform_detector.dart';

/// Manages Firebase service initialization with platform-specific configuration.
///
/// This service handles:
/// - Platform-specific Firebase initialization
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
          options: firebasePlatformOptions(),
        );
        Zap.log('Firebase initialized successfully');
      } else {
        Zap.log('Firebase already initialized (hot restart)');
      }

      // Local emulator builds (--dart-define=FIREBASE_EMULATOR_HOST) only.
      await connectFirebaseEmulators();

      // App Check must be active before the first RTDB/Firestore/Functions
      // request so every call carries a token. It is idempotent. Emulators
      // do not verify it, so emulator builds skip it.
      if (!firebaseEmulatorEnabled) await activateFirebaseAppCheck();

      // Persistence must be set before any RTDB usage — skip if already live
      // (and for emulator builds, so stale local data never survives).
      if (firebaseEmulatorEnabled) {
        Zap.log('Firebase RTDB persistence skipped (emulator build)');
      } else if (!alreadyInitialized &&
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
