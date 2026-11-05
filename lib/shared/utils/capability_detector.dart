import 'platform_detector.dart';
import 'browser_camera_capability_stub.dart'
    if (dart.library.js_interop) 'browser_camera_capability_web.dart';

/// Capability detection utility for determining platform-specific
/// feature support and availability.
class CapabilityDetector {
  /// Returns true if the platform supports camera access for QR scanning
  static bool hasCameraSupport() {
    // The scanner requests permission and reports missing cameras itself.
    return PlatformDetector.isMobile ||
        (PlatformDetector.isWeb && browserCameraAvailable);
  }

  /// Returns true if the platform supports local and push notifications
  static bool hasNotificationSupport() {
    // Notification support is available on both mobile and desktop platforms
    return PlatformDetector.isMobile || PlatformDetector.isDesktop;
  }

  /// Returns true if the platform supports background services
  static bool hasBackgroundServiceSupport() {
    // Background services are supported on mobile platforms
    return PlatformDetector.isMobile;
  }

  /// Returns true if the platform supports Firebase App Check
  static bool hasFirebaseAppCheckSupport() {
    // Production attestation providers exist only for Android and iOS.
    return PlatformDetector.isMobile;
  }

  /// Returns true if the platform supports Firebase Crashlytics
  static bool hasFirebaseCrashlyticsSupport() {
    // Crashlytics is officially supported on Android and iOS in Flutter
    return PlatformDetector.isAndroid || PlatformDetector.isIOS;
  }

  /// Returns true if the platform supports Firebase Performance Monitoring
  static bool hasFirebasePerformanceSupport() {
    return PlatformDetector.isAndroid ||
        PlatformDetector.isIOS ||
        PlatformDetector.isWeb;
  }

  /// Returns true if the platform supports Firebase Analytics
  static bool hasFirebaseAnalyticsSupport() {
    return PlatformDetector.isAndroid ||
        PlatformDetector.isIOS ||
        PlatformDetector.isWeb;
  }

  /// Returns true if the platform supports Firebase Realtime Database persistence
  static bool hasFirebasePersistenceSupport() {
    // Firebase persistence is supported on Android and iOS
    return PlatformDetector.isAndroid || PlatformDetector.isIOS;
  }

  /// Returns true if the platform supports Firebase Cloud Messaging
  static bool hasFirebaseMessagingSupport() {
    // FCM is supported on mobile platforms
    return PlatformDetector.isMobile;
  }

  /// Returns true if the platform requires runtime permissions
  static bool requiresRuntimePermissions() {
    // Runtime permissions are required on mobile platforms
    return PlatformDetector.isMobile;
  }

  /// Returns true if the platform supports QR code generation
  static bool hasQRGenerationSupport() {
    // QR generation is supported on all platforms
    return true;
  }

  /// Returns true if the platform supports file picking
  static bool hasFilePickerSupport() {
    // File picker is supported on all platforms
    return true;
  }

  /// Folder selection requires a native file-system picker.
  static bool hasDirectoryPickerSupport() => !PlatformDetector.isWeb;

  /// Native installers and code-push updaters do not run in browsers.
  static bool hasNativeUpdateSupport() => !PlatformDetector.isWeb;

  /// Returns true if the platform supports share handler functionality
  static bool hasShareHandlerSupport() {
    // Share handler is fully supported on mobile platforms
    // Limited support on desktop platforms
    return PlatformDetector.isMobile;
  }

  /// Returns true if the platform supports WebRTC
  static bool hasWebRTCSupport() {
    // WebRTC is supported on all platforms
    return true;
  }

  /// Returns true if the platform supports local database (drift/sqlite)
  static bool hasDatabaseSupport() {
    // Database support is available on all platforms
    return true;
  }

  /// Returns true if the platform supports direct LAN transport transfers
  static bool hasLanTransportSupport() {
    // LAN transports bind raw sockets; unsupported on web
    return !PlatformDetector.isWeb &&
        (PlatformDetector.isMobile || PlatformDetector.isDesktop);
  }

  /// Returns true if the platform supports nearby peer discovery
  static bool hasNearbyDiscoverySupport() {
    // Nearby discovery uses NSD/multicast; unsupported on web
    return !PlatformDetector.isWeb &&
        (PlatformDetector.isMobile || PlatformDetector.isDesktop);
  }
}
