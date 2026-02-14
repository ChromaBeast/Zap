# UniShare Platform Compatibility Guide

**Version:** 1.0.1  
**Last Updated:** 2025-01-XX  
**Target Platforms:** Android, iOS, Windows

## Table of Contents

1. [Overview](#overview)
2. [Platform Support Summary](#platform-support-summary)
3. [Feature Compatibility Matrix](#feature-compatibility-matrix)
4. [Platform-Specific Implementation Details](#platform-specific-implementation-details)
5. [Graceful Fallbacks](#graceful-fallbacks)
6. [Play Store Readiness](#play-store-readiness)
7. [Developer Guidelines](#developer-guidelines)
8. [Testing Recommendations](#testing-recommendations)

---

## Overview

UniShare is a cross-platform P2P file sharing application built with Flutter, supporting Android, iOS, and Windows platforms. This guide provides comprehensive documentation of platform-specific features, limitations, and implementation details to help developers understand and maintain the application's cross-platform compatibility.

### Key Technologies

- **Flutter SDK:** 3.38.6 (Dart 3.10.7)
- **Firebase Services:** Auth, Realtime Database, Firestore, Functions, Messaging, App Check
- **WebRTC:** flutter_webrtc for P2P file transfers
- **QR Codes:** mobile_scanner for scanning, qr_flutter for generation
- **Local Database:** drift with sqlite3
- **Permissions:** permission_handler
- **File Handling:** file_picker, share_handler

### Platform Versions

- **Android:** Min SDK 28 (Android 9.0), Target SDK 35 (Android 15)
- **iOS:** Min iOS 13.0
- **Windows:** Windows 10+

---

## Platform Support Summary

### Overall Compatibility

| Platform | Features Supported | Support Level |
|----------|-------------------|---------------|
| **Android** | 20/22 (91%) | ✅ Excellent |
| **iOS** | 22/22 (100%) | ✅ Excellent |
| **Windows** | 12/22 (55%) | ⚠️ Good with Limitations |

### Feature Categories

| Category | Android | iOS | Windows |
|----------|---------|-----|---------|
| Firebase Services | 5/6 | 6/6 | 4/6 |
| WebRTC | 2/2 | 2/2 | 2/2 |
| QR Functionality | 2/2 | 2/2 | 1/2 |
| File Handling | 3/3 | 3/3 | 3/3 |
| Notifications | 2/2 | 2/2 | 0/2 |
| Permissions | 3/3 | 3/3 | 0/3 |
| Database | 2/2 | 2/2 | 2/2 |
| Device/Network Info | 2/2 | 2/2 | 2/2 |

---

## Feature Compatibility Matrix

### Firebase Services

#### Firebase Authentication
- **Android:** ✅ Fully Supported
- **iOS:** ✅ Fully Supported
- **Windows:** ✅ Fully Supported
- **Notes:** Email/password authentication works identically across all platforms

#### Firebase Realtime Database
- **Android:** ✅ Fully Supported (with persistence)
- **iOS:** ✅ Fully Supported (with persistence)
- **Windows:** ⚠️ Platform-Specific (no persistence)
- **Notes:** 
  - Offline persistence enabled on mobile platforms for better offline experience
  - Windows uses in-memory cache only due to platform limitations
  - See `lib/core/services/firebase_service_manager.dart` for implementation

#### Firebase Firestore
- **Android:** ✅ Fully Supported
- **iOS:** ✅ Fully Supported
- **Windows:** ✅ Fully Supported
- **Notes:** Full offline support on all platforms

#### Firebase Functions
- **Android:** ✅ Fully Supported
- **iOS:** ✅ Fully Supported
- **Windows:** ✅ Fully Supported
- **Notes:** Cloud Functions callable from all platforms

#### Firebase Messaging (FCM)
- **Android:** ✅ Fully Supported
- **iOS:** ✅ Fully Supported
- **Windows:** ❌ Unsupported
- **Notes:**
  - Android: Full FCM support with background notifications
  - iOS: FCM via APNs integration
  - Windows: In-app status updates used as fallback
  - See [Graceful Fallbacks](#graceful-fallbacks) section

#### Firebase App Check
- **Android:** ✅ Fully Supported (Play Integrity)
- **iOS:** ✅ Fully Supported (App Attest)
- **Windows:** ❌ Unsupported
- **Notes:**
  - Android uses Play Integrity provider for production
  - iOS uses App Attest provider for production
  - Windows skips App Check initialization
  - See `lib/core/services/firebase_service_manager.dart`

### WebRTC Features

#### P2P Connections
- **Android:** ✅ Fully Supported
- **iOS:** ✅ Fully Supported
- **Windows:** ✅ Fully Supported
- **Notes:**
  - Peer connections work reliably across all platforms
  - Windows may require Windows Firewall approval on first use
  - Network change handling implemented for all platforms

#### File Transfer
- **Android:** ✅ Fully Supported
- **iOS:** ✅ Fully Supported
- **Windows:** ✅ Fully Supported
- **Notes:**
  - Cross-platform transfers work between any combination of platforms
  - Tested: Android ↔ iOS, Android ↔ Windows, iOS ↔ Windows
  - Transfer progress tracking available on all platforms

### QR Code Features

#### QR Code Scanning
- **Android:** ✅ Fully Supported
- **iOS:** ✅ Fully Supported
- **Windows:** ❌ Unsupported
- **Notes:**
  - Mobile platforms use camera-based scanning with permission handling
  - Windows provides manual code entry as alternative
  - See `lib/core/services/qr_module_manager.dart`

#### QR Code Generation
- **Android:** ✅ Fully Supported
- **iOS:** ✅ Fully Supported
- **Windows:** ✅ Fully Supported
- **Notes:** QR code generation works identically on all platforms

### File Handling

#### File Picker
- **Android:** ✅ Fully Supported
- **iOS:** ✅ Fully Supported
- **Windows:** ✅ Fully Supported
- **Notes:**
  - Android: Scoped storage support for API 29+
  - iOS: Document picker with app sandbox support
  - Windows: Standard Windows file picker

#### Share Handler
- **Android:** ✅ Fully Supported
- **iOS:** ✅ Fully Supported
- **Windows:** ⚠️ Platform-Specific (limited)
- **Notes:**
  - Android: Full share intent support for receiving files
  - iOS: Share extension support
  - Windows: Standard file picker used as alternative

#### File Path Handling
- **Android:** ✅ Fully Supported
- **iOS:** ✅ Fully Supported
- **Windows:** ✅ Fully Supported
- **Notes:**
  - Android: Handles content:// URIs and file:// paths
  - iOS: Handles app sandbox paths
  - Windows: Handles Windows paths including UNC paths
  - See `lib/core/services/file_system_manager.dart`

### Notifications

#### Local Notifications
- **Android:** ✅ Fully Supported
- **iOS:** ✅ Fully Supported
- **Windows:** ❌ Unsupported
- **Notes:**
  - Mobile platforms have full local notification support
  - Windows uses in-app status updates instead
  - See `lib/core/services/notification_manager.dart`

#### Push Notifications
- **Android:** ✅ Fully Supported
- **iOS:** ✅ Fully Supported
- **Windows:** ❌ Unsupported
- **Notes:**
  - Android: FCM push notifications with background handling
  - iOS: FCM push notifications via APNs
  - Windows: In-app status updates used as fallback

### Permissions

#### Camera Permission
- **Android:** ✅ Fully Supported
- **iOS:** ✅ Fully Supported
- **Windows:** ❌ Not Applicable
- **Notes:**
  - Runtime camera permission requested for QR scanning
  - Permission denial handled gracefully with user guidance
  - See `lib/core/services/permission_manager.dart`

#### Storage Permission
- **Android:** ⚠️ Platform-Specific (API level dependent)
- **iOS:** ✅ Fully Supported
- **Windows:** ❌ Not Applicable
- **Notes:**
  - Android API 33+: READ_MEDIA_IMAGES, READ_MEDIA_VIDEO, READ_MEDIA_AUDIO
  - Android API <33: READ_EXTERNAL_STORAGE
  - iOS: Handled through document picker, no explicit permission needed
  - Windows: Standard file picker used, no permissions required

#### Notification Permission
- **Android:** ⚠️ Platform-Specific (API 33+)
- **iOS:** ✅ Fully Supported
- **Windows:** ❌ Not Applicable
- **Notes:**
  - Android 13+ (API 33+): POST_NOTIFICATIONS permission required
  - iOS: Notification permission requested at runtime
  - Windows: No notification features, permission not applicable

### Database

#### Local Database (Drift)
- **Android:** ✅ Fully Supported
- **iOS:** ✅ Fully Supported
- **Windows:** ✅ Fully Supported
- **Notes:**
  - Android/iOS: SQLite with sqlite3_flutter_libs for native support
  - Windows: SQLite with appropriate Windows bindings
  - All platforms use drift for type-safe database access

#### Database Migrations
- **Android:** ✅ Fully Supported
- **iOS:** ✅ Fully Supported
- **Windows:** ✅ Fully Supported
- **Notes:** Database migrations execute consistently across all platforms

### Device and Network Info

#### Device Info
- **Android:** ✅ Fully Supported
- **iOS:** ✅ Fully Supported
- **Windows:** ✅ Fully Supported
- **Notes:** Device information available on all platforms via device_info_plus

#### Network Info
- **Android:** ✅ Fully Supported
- **iOS:** ✅ Fully Supported
- **Windows:** ✅ Fully Supported
- **Notes:** Network information available on all platforms via connectivity_plus

---

## Platform-Specific Implementation Details

### Android

#### Build Configuration

```kotlin
// android/app/build.gradle.kts
android {
    compileSdk = 35
    
    defaultConfig {
        minSdk = 28
        targetSdk = 35
        multiDexEnabled = true
    }
    
    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    
    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}
```

#### Required Permissions

```xml
<!-- Network -->
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
<uses-permission android:name="android.permission.ACCESS_WIFI_STATE" />
<uses-permission android:name="android.permission.CHANGE_WIFI_MULTICAST_STATE" />

<!-- Camera -->
<uses-permission android:name="android.permission.CAMERA" />

<!-- Storage (API 33+) -->
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
<uses-permission android:name="android.permission.READ_MEDIA_VIDEO" />
<uses-permission android:name="android.permission.READ_MEDIA_AUDIO" />

<!-- Storage (API < 33) -->
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" 
                 android:maxSdkVersion="32" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"
                 android:maxSdkVersion="32" />

<!-- Notifications (API 33+) -->
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />

<!-- Services -->
<uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_DATA_SYNC" />
<uses-permission android:name="android.permission.WAKE_LOCK" />
```

#### ProGuard Rules

Key ProGuard rules for release builds:

```proguard
# Firebase
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }

# WebRTC
-keep class org.webrtc.** { *; }

# GetX
-keep class com.example.unishare.** { *; }
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}

# Drift/SQLite
-keep class * extends com.google.gson.TypeAdapter
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer
```

#### API Level Specific Handling

```dart
// Storage permissions based on API level
Future<bool> _requestAndroidStoragePermission() async {
  if (Platform.isAndroid) {
    final androidInfo = await DeviceInfoPlugin().androidInfo;
    if (androidInfo.version.sdkInt >= 33) {
      // API 33+: Request granular media permissions
      final statuses = await [
        Permission.photos,
        Permission.videos,
        Permission.audio,
      ].request();
      return statuses.values.every((status) => status.isGranted);
    } else {
      // API < 33: Request READ_EXTERNAL_STORAGE
      return await Permission.storage.request().isGranted;
    }
  }
  return true;
}
```

### iOS

#### Info.plist Configuration

```xml
<!-- Camera Permission -->
<key>NSCameraUsageDescription</key>
<string>UniShare needs camera access to scan QR codes for connecting with other devices</string>

<!-- Photo Library Permission -->
<key>NSPhotoLibraryUsageDescription</key>
<string>UniShare needs access to your photo library to share images</string>

<!-- Notification Permission -->
<key>NSUserNotificationsUsageDescription</key>
<string>UniShare needs notification permission to alert you about file transfers</string>
```

#### Platform-Specific Features

- **App Sandbox:** All file operations respect iOS app sandbox
- **Background Modes:** Configured for background fetch and remote notifications
- **App Attest:** Used for Firebase App Check in production
- **APNs Integration:** Required for Firebase Cloud Messaging

### Windows

#### Platform Limitations

Windows has several limitations compared to mobile platforms:

1. **No Camera Support:** QR scanning unavailable
2. **No Firebase Messaging:** Push notifications not supported
3. **No Firebase App Check:** Security feature unavailable
4. **No Runtime Permissions:** Permission system not applicable
5. **No System Notifications:** Local notifications unavailable

#### Graceful Degradation

The application handles Windows limitations through:

- Manual code entry for connections (instead of QR scanning)
- In-app status updates (instead of system notifications)
- Standard file picker (instead of share intents)
- Firebase RTDB without persistence (in-memory cache only)

#### Windows-Specific Code

```dart
// Example: Platform detection and fallback
if (Platform.isWindows) {
  // Use in-app status updates instead of notifications
  _showInAppStatus('File transfer completed');
} else {
  // Show system notification on mobile
  await _notificationManager.showNotification(
    title: 'Transfer Complete',
    body: 'File received successfully',
  );
}
```

---

## Graceful Fallbacks

### QR Scanning on Windows

**Issue:** Windows devices typically don't have cameras, making QR scanning impossible.

**Fallback:**
```dart
// lib/core/services/qr_module_manager.dart
Future<String?> scanQRCode() async {
  if (!canScan) {
    // Show manual code entry dialog
    return await _showManualCodeEntryDialog();
  }
  return await _performScan();
}
```

**User Experience:**
- Mobile: Camera-based QR scanning
- Windows: Manual 6-digit code entry dialog

### Notifications on Windows

**Issue:** Windows doesn't support local or push notifications through Flutter plugins.

**Fallback:**
```dart
// lib/core/services/notification_manager.dart
Future<void> showNotification({
  required String title,
  required String body,
}) async {
  if (!isSupported) {
    // Show in-app status update
    return showInAppStatus(message: '$title: $body');
  }
  // Show system notification on mobile
  await _flutterLocalNotificationsPlugin.show(...);
}
```

**User Experience:**
- Mobile: System notifications with sound and vibration
- Windows: In-app banner or status bar updates

### Firebase App Check on Windows

**Issue:** Firebase App Check is not available on Windows.

**Fallback:**
```dart
// lib/core/services/firebase_service_manager.dart
Future<void> _initializeAppCheck() async {
  if (Platform.isAndroid || Platform.isIOS || Platform.isMacOS) {
    await FirebaseAppCheck.instance.activate(
      androidProvider: AndroidProvider.playIntegrity,
      appleProvider: AppleProvider.appAttest,
    );
  }
  // Windows: Skip App Check initialization
}
```

**Security Consideration:**
- Mobile: Full App Check protection against abuse
- Windows: Rely on Firebase Security Rules and user authentication

### Firebase RTDB Persistence on Windows

**Issue:** Firebase Realtime Database persistence is not supported on Windows.

**Fallback:**
```dart
// lib/core/services/firebase_service_manager.dart
Future<void> _enableDatabasePersistence() async {
  if (Platform.isAndroid || Platform.isIOS) {
    await FirebaseDatabase.instance.setPersistenceEnabled(true);
  }
  // Windows: Use in-memory cache only
}
```

**User Experience:**
- Mobile: Offline data access and automatic sync
- Windows: Requires active internet connection for all operations

### Share Handler on Windows

**Issue:** Windows has limited support for share intents.

**Fallback:**
```dart
// Use standard file picker as alternative
if (Platform.isWindows) {
  final result = await FilePicker.platform.pickFiles(
    allowMultiple: true,
  );
  // Process selected files
} else {
  // Mobile: Handle share intents
  shareHandlerPlatform.getSharedFiles();
}
```

---

## Play Store Readiness

### Validation Results

The Play Store validator has been run with the following results:

| Check | Status | Details |
|-------|--------|---------|
| Signing Configuration | ⚠️ Action Required | Keystore file needs to be generated |
| Permission Declaration | ✅ Passed | All required permissions declared |
| Firebase Configuration | ✅ Passed | google-services.json present and valid |
| App Versioning | ✅ Passed | Version 1.0.1 (build 2) |
| Build Configuration | ✅ Passed | ProGuard, multi-dex, desugaring enabled |
| Target SDK Version | ✅ Passed | API 35 (exceeds requirement) |
| ProGuard Rules | ✅ Passed | Comprehensive rules present |

### Action Required: Generate Keystore

To complete Play Store readiness, generate a release keystore:

```bash
keytool -genkey -v -keystore android/upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias upload
```

Then update `android/key.properties`:

```properties
storePassword=<your-store-password>
keyPassword=<your-key-password>
keyAlias=upload
storeFile=upload-keystore.jks
```

### Release Build Commands

```bash
# Build release APK
flutter build apk --release

# Build release App Bundle (recommended for Play Store)
flutter build appbundle --release
```

### Pre-Submission Checklist

- [x] Target SDK 35 (meets API 34+ requirement)
- [x] All required permissions declared
- [x] Firebase configuration files present
- [x] ProGuard rules configured
- [x] Multi-dex enabled
- [x] Code shrinking enabled
- [x] Resource shrinking enabled
- [ ] Release keystore generated
- [ ] Manual testing on physical device completed
- [ ] Store listing prepared
- [ ] Privacy policy URL ready
- [ ] App screenshots prepared

---

## Developer Guidelines

### Adding New Features

When adding new features to UniShare, follow these guidelines to maintain cross-platform compatibility:

#### 1. Check Platform Support

Before implementing a feature, verify platform support:

```dart
import 'dart:io';

if (Platform.isAndroid || Platform.isIOS) {
  // Mobile-only feature
} else if (Platform.isWindows) {
  // Windows-specific implementation or fallback
}
```

#### 2. Use Capability Detection

Use the `CapabilityDetector` class to check feature availability:

```dart
// lib/core/utils/capability_detector.dart
if (CapabilityDetector.hasCameraSupport()) {
  // Implement camera feature
} else {
  // Provide alternative
}
```

#### 3. Implement Graceful Fallbacks

Always provide fallbacks for unsupported features:

```dart
Future<void> performAction() async {
  try {
    if (featureSupported) {
      await primaryImplementation();
    } else {
      await fallbackImplementation();
    }
  } catch (e) {
    logger.error('Feature failed: $e');
    await showErrorToUser();
  }
}
```

#### 4. Update Documentation

When adding features, update:
- Feature compatibility matrix
- Platform-specific implementation notes
- Graceful fallback documentation
- Developer guidelines

### Testing New Features

#### Unit Tests

```dart
test('Feature works on supported platforms', () {
  // Test implementation
});

test('Feature provides fallback on unsupported platforms', () {
  // Test fallback
});
```

#### Property-Based Tests

```dart
testProperty('Feature behaves consistently across platforms', 
  forAll: platformGenerator,
  test: (platform) {
    // Test property holds for all platforms
  },
);
```

#### Manual Testing

Test on all target platforms:
1. Android (multiple API levels: 28, 33, 35)
2. iOS (multiple versions if possible)
3. Windows (Windows 10 and 11)

### Code Organization

```
lib/
├── core/
│   ├── services/
│   │   ├── firebase_service_manager.dart
│   │   ├── qr_module_manager.dart
│   │   ├── file_system_manager.dart
│   │   ├── notification_manager.dart
│   │   ├── permission_manager.dart
│   │   ├── compatibility_auditor.dart
│   │   └── play_store_validator.dart
│   └── utils/
│       ├── platform_detector.dart
│       └── capability_detector.dart
```

### Best Practices

1. **Platform Detection:** Use `Platform.isX` for platform-specific code
2. **Capability Detection:** Use `CapabilityDetector` for feature availability
3. **Error Handling:** Always handle platform-specific errors gracefully
4. **Logging:** Log platform-specific behavior for debugging
5. **Documentation:** Document all platform differences
6. **Testing:** Test on all platforms before release
7. **Fallbacks:** Provide meaningful alternatives for unsupported features

---

## Testing Recommendations

### Automated Testing

#### Unit Tests
- Test platform detection logic
- Test capability detection
- Test graceful fallback mechanisms
- Test error handling

#### Property-Based Tests
- Test universal properties across platforms
- Test consistency of behavior
- Test error handling properties

#### Integration Tests
- Test Firebase services on each platform
- Test WebRTC connections between platforms
- Test file operations on each platform

### Manual Testing

#### Android Testing Priority

**High Priority:**
1. Firebase authentication and database operations
2. WebRTC file transfers
3. QR code scanning and generation
4. Permission requests (camera, storage, notifications)
5. File picker and share intents
6. Local and push notifications

**Medium Priority:**
7. Database operations and migrations
8. Network change handling
9. Background service behavior
10. ProGuard/R8 obfuscation (release build)

**Low Priority:**
11. Device info retrieval
12. Network info detection

#### iOS Testing Priority

**High Priority:**
1. Firebase services
2. WebRTC file transfers
3. QR code functionality
4. Permission requests
5. File picker and share extensions

**Medium Priority:**
6. Notifications (local and push)
7. Database operations
8. Background modes

#### Windows Testing Priority

**High Priority:**
1. Firebase services (without App Check)
2. WebRTC file transfers
3. File picker
4. Manual code entry (QR alternative)

**Medium Priority:**
5. In-app status updates (notification fallback)
6. Database operations
7. Windows Firewall handling

### Cross-Platform Testing

Test file transfers between all platform combinations:
- Android ↔ Android
- iOS ↔ iOS
- Windows ↔ Windows
- Android ↔ iOS
- Android ↔ Windows
- iOS ↔ Windows

### Performance Testing

- Measure file transfer speeds on each platform
- Test with various file sizes (1MB, 10MB, 100MB, 1GB)
- Test with poor network conditions
- Test with multiple simultaneous transfers

### Regression Testing

After any platform-specific changes:
1. Run full test suite (625 tests)
2. Verify all property-based tests pass
3. Test on all platforms
4. Verify graceful fallbacks still work
5. Check for new platform-specific issues

---

## Appendix

### Related Documentation

- [Feature Compatibility Matrix](feature_compatibility_matrix.md)
- [Play Store Validation Report](play_store_validation_report.txt)
- [Android Release Test Results](android_release_test_results.md)
- [Cross-Platform Compatibility Summary](cross_platform_compatibility_summary.md)

### Useful Commands

```bash
# Run all tests
flutter test

# Run tests with coverage
flutter test --coverage

# Build for specific platform
flutter build apk --release          # Android APK
flutter build appbundle --release    # Android App Bundle
flutter build ios --release          # iOS
flutter build windows --release      # Windows

# Check for platform-specific issues
flutter analyze

# Generate compatibility report
flutter run lib/tools/generate_compatibility_report.dart
```

### Contact and Support

For questions about platform compatibility:
- Review this guide and related documentation
- Check the feature compatibility matrix
- Consult the design document
- Review platform-specific code in `lib/core/services/`

---

**Document Version:** 1.0  
**Last Updated:** 2025-01-XX  
**Maintained By:** UniShare Development Team
