import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Helper class for setting up and tearing down Firebase in tests
class FirebaseTestHelper {
  static bool _isSetup = false;

  /// Sets up Firebase for testing
  /// 
  /// This method initializes Firebase with test-safe options.
  /// It's safe to call multiple times - subsequent calls are no-ops.
  static Future<void> setupFirebase() async {
    if (_isSetup) {
      return;
    }

    try {
      // Check if Firebase is already initialized
      if (Firebase.apps.isEmpty) {
        // Initialize Firebase with test options
        await Firebase.initializeApp(
          options: _getTestFirebaseOptions(),
        );
      }
      _isSetup = true;
    } catch (e) {
      if (kDebugMode) {
        print('Firebase setup error (may be safe to ignore): $e');
      }
      // Mark as setup even if initialization fails to prevent repeated attempts
      _isSetup = true;
    }
  }

  /// Tears down Firebase after testing
  /// 
  /// This method deletes all Firebase apps to clean up after tests.
  static Future<void> teardownFirebase() async {
    if (!_isSetup) {
      return;
    }

    try {
      // Delete all Firebase apps
      for (final app in Firebase.apps) {
        await app.delete();
      }
      _isSetup = false;
    } catch (e) {
      if (kDebugMode) {
        print('Firebase teardown error (may be safe to ignore): $e');
      }
      // Mark as not setup even if deletion fails
      _isSetup = false;
    }
  }

  /// Resets the setup state (for testing purposes)
  static void resetForTesting() {
    _isSetup = false;
  }

  /// Returns test-safe Firebase options
  /// 
  /// These options use the actual project configuration but are safe
  /// for testing purposes.
  static FirebaseOptions _getTestFirebaseOptions() {
    // Use platform-specific test options
    if (defaultTargetPlatform == TargetPlatform.android) {
      return const FirebaseOptions(
        apiKey: 'AIzaSyCXfJDnb7Q3nv2t2aKqb43aBB1bSH8luFA',
        appId: '1:648089645835:android:960bf9c75131957105e80e',
        messagingSenderId: '648089645835',
        projectId: 'unishare-sheersh',
        databaseURL: 'https://unishare-sheersh-default-rtdb.firebaseio.com',
        storageBucket: 'unishare-sheersh.firebasestorage.app',
      );
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      return const FirebaseOptions(
        apiKey: 'AIzaSyB9qZjW1lKjUvJ_hLM3m7lj6W52RmkCs9k',
        appId: '1:648089645835:ios:72791364c735a3ad05e80e',
        messagingSenderId: '648089645835',
        projectId: 'unishare-sheersh',
        databaseURL: 'https://unishare-sheersh-default-rtdb.firebaseio.com',
        storageBucket: 'unishare-sheersh.firebasestorage.app',
        iosClientId: '648089645835-32cgrp10delklhtgvhdatuuoataonbi5.apps.googleusercontent.com',
        iosBundleId: 'com.sheersh.unishare',
      );
    } else {
      // Default to web/Windows options for other platforms
      return const FirebaseOptions(
        apiKey: 'AIzaSyDYBeY_zHGFDEo6fZMctlUt9THazhRAaAY',
        appId: '1:648089645835:web:1493222085f1a94f05e80e',
        messagingSenderId: '648089645835',
        projectId: 'unishare-sheersh',
        authDomain: 'unishare-sheersh.firebaseapp.com',
        databaseURL: 'https://unishare-sheersh-default-rtdb.firebaseio.com',
        storageBucket: 'unishare-sheersh.firebasestorage.app',
      );
    }
  }
}
