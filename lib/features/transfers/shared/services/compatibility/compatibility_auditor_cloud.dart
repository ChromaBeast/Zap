part of 'compatibility_auditor.dart';

extension CompatibilityAuditorCloud on CompatibilityAuditor {
  /// Audits Firebase services for platform-specific limitations
  Future<Map<String, PlatformCompatibility>> auditFirebaseServices() async {
    AppResources.log('CompatibilityAuditor: Auditing Firebase services');

    return {
      'Firebase Auth': PlatformCompatibility(
        featureName: 'Firebase Auth',
        androidStatus: PlatformStatus.supported,
        iosStatus: PlatformStatus.supported,
        windowsStatus: PlatformStatus.supported,
        notes: {
          'all': 'Firebase Authentication is fully supported on all platforms',
        },
      ),
      'Firebase Realtime Database': PlatformCompatibility(
        featureName: 'Firebase Realtime Database',
        androidStatus: PlatformStatus.supported,
        iosStatus: PlatformStatus.supported,
        windowsStatus: PlatformStatus.platformSpecific,
        notes: {
          'android': 'Full support with offline persistence enabled',
          'ios': 'Full support with offline persistence enabled',
          'windows':
              'Supported but persistence is disabled (not available on Windows)',
        },
      ),
      'Firebase Firestore': PlatformCompatibility(
        featureName: 'Firebase Firestore',
        androidStatus: PlatformStatus.supported,
        iosStatus: PlatformStatus.supported,
        windowsStatus: PlatformStatus.supported,
        notes: {
          'all': 'Firestore is fully supported on all platforms',
        },
      ),
      'Firebase Functions': PlatformCompatibility(
        featureName: 'Firebase Functions',
        androidStatus: PlatformStatus.supported,
        iosStatus: PlatformStatus.supported,
        windowsStatus: PlatformStatus.supported,
        notes: {
          'all': 'Cloud Functions can be called from all platforms',
        },
      ),
      'Firebase Messaging': PlatformCompatibility(
        featureName: 'Firebase Messaging',
        androidStatus: PlatformStatus.supported,
        iosStatus: PlatformStatus.supported,
        windowsStatus: PlatformStatus.unsupported,
        notes: {
          'android': 'Full FCM support with background notifications',
          'ios': 'Full FCM support with APNs integration',
          'windows':
              'FCM not supported - in-app status updates used as fallback',
        },
      ),
      'Firebase App Check': PlatformCompatibility(
        featureName: 'Firebase App Check',
        androidStatus: PlatformStatus.supported,
        iosStatus: PlatformStatus.supported,
        windowsStatus: PlatformStatus.unsupported,
        notes: {
          'android': 'Play Integrity provider used for production',
          'ios': 'App Attest provider used for production',
          'windows': 'App Check not available on Windows',
        },
      ),
    };
  }

  /// Audits WebRTC compatibility across platforms
  Future<Map<String, PlatformCompatibility>> auditWebRTC() async {
    AppResources.log('CompatibilityAuditor: Auditing WebRTC');

    return {
      'WebRTC P2P Connections': PlatformCompatibility(
        featureName: 'WebRTC P2P Connections',
        androidStatus: PlatformStatus.supported,
        iosStatus: PlatformStatus.supported,
        windowsStatus: PlatformStatus.supported,
        notes: {
          'all': 'WebRTC peer-to-peer connections work on all platforms',
          'windows': 'May require Windows Firewall approval on first use',
        },
      ),
      'WebRTC File Transfer': PlatformCompatibility(
        featureName: 'WebRTC File Transfer',
        androidStatus: PlatformStatus.supported,
        iosStatus: PlatformStatus.supported,
        windowsStatus: PlatformStatus.supported,
        notes: {
          'all': 'File transfers work between any combination of platforms',
        },
      ),
    };
  }

  /// Audits QR module compatibility across platforms
  Future<Map<String, PlatformCompatibility>> auditQRModule() async {
    AppResources.log('CompatibilityAuditor: Auditing QR module');

    return {
      'QR Code Scanning': PlatformCompatibility(
        featureName: 'QR Code Scanning',
        androidStatus: PlatformStatus.supported,
        iosStatus: PlatformStatus.supported,
        windowsStatus: PlatformStatus.unsupported,
        notes: {
          'android': 'Full camera-based QR scanning with permission handling',
          'ios': 'Full camera-based QR scanning with permission handling',
          'windows':
              'QR scanning unavailable - manual code entry provided as alternative',
        },
      ),
      'QR Code Generation': PlatformCompatibility(
        featureName: 'QR Code Generation',
        androidStatus: PlatformStatus.supported,
        iosStatus: PlatformStatus.supported,
        windowsStatus: PlatformStatus.supported,
        notes: {
          'all': 'QR code generation works on all platforms',
        },
      ),
    };
  }
}
