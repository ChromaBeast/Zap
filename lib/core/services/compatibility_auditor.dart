import 'dart:convert';
import 'package:get/get.dart';
import '../utils/platform_detector.dart';
import '../utils/capability_detector.dart';

/// Analyzes and documents feature compatibility across platforms.
///
/// This service audits all application features and generates a comprehensive
/// feature matrix documenting compatibility status for Android, iOS, and Windows.
class CompatibilityAuditor extends GetxService {
  /// Audits all features and generates a complete feature matrix
  Future<FeatureMatrix> auditAllFeatures() async {
    Get.log('CompatibilityAuditor: Starting comprehensive audit');

    final features = <String, PlatformCompatibility>{};

    // Audit all feature categories
    features.addAll(await auditFirebaseServices());
    features.addAll(await auditWebRTC());
    features.addAll(await auditQRModule());
    features.addAll(await auditFileSystem());
    features.addAll(await auditNotifications());
    features.addAll(await auditPermissions());
    features.addAll(await auditDatabase());
    features.addAll(await auditDeviceAndNetworkInfo());

    Get.log('CompatibilityAuditor: Audit complete - ${features.length} features analyzed');

    return FeatureMatrix(features: features);
  }

  /// Audits Firebase services for platform-specific limitations
  Future<Map<String, PlatformCompatibility>> auditFirebaseServices() async {
    Get.log('CompatibilityAuditor: Auditing Firebase services');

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
          'windows': 'Supported but persistence is disabled (not available on Windows)',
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
          'windows': 'FCM not supported - in-app status updates used as fallback',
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
    Get.log('CompatibilityAuditor: Auditing WebRTC');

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
    Get.log('CompatibilityAuditor: Auditing QR module');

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

  /// Audits file system functionality across platforms
  Future<Map<String, PlatformCompatibility>> auditFileSystem() async {
    Get.log('CompatibilityAuditor: Auditing file system');

    return {
      'File Picker': PlatformCompatibility(
        featureName: 'File Picker',
        androidStatus: PlatformStatus.supported,
        iosStatus: PlatformStatus.supported,
        windowsStatus: PlatformStatus.supported,
        notes: {
          'android': 'Scoped storage support for API 29+',
          'ios': 'Document picker with app sandbox support',
          'windows': 'Standard Windows file picker',
        },
      ),
      'Share Handler': PlatformCompatibility(
        featureName: 'Share Handler',
        androidStatus: PlatformStatus.supported,
        iosStatus: PlatformStatus.supported,
        windowsStatus: PlatformStatus.platformSpecific,
        notes: {
          'android': 'Full share intent support for receiving files',
          'ios': 'Share extension support for receiving files',
          'windows': 'Limited support - standard file picker used as alternative',
        },
      ),
      'File Path Handling': PlatformCompatibility(
        featureName: 'File Path Handling',
        androidStatus: PlatformStatus.supported,
        iosStatus: PlatformStatus.supported,
        windowsStatus: PlatformStatus.supported,
        notes: {
          'android': 'Handles content:// URIs and file:// paths',
          'ios': 'Handles app sandbox paths',
          'windows': 'Handles Windows paths including UNC paths',
        },
      ),
    };
  }

  /// Audits notification system compatibility across platforms
  Future<Map<String, PlatformCompatibility>> auditNotifications() async {
    Get.log('CompatibilityAuditor: Auditing notifications');

    return {
      'Local Notifications': PlatformCompatibility(
        featureName: 'Local Notifications',
        androidStatus: PlatformStatus.supported,
        iosStatus: PlatformStatus.supported,
        windowsStatus: PlatformStatus.unsupported,
        notes: {
          'android': 'Full local notification support',
          'ios': 'Full local notification support',
          'windows': 'Not supported - in-app status updates used instead',
        },
      ),
      'Push Notifications': PlatformCompatibility(
        featureName: 'Push Notifications',
        androidStatus: PlatformStatus.supported,
        iosStatus: PlatformStatus.supported,
        windowsStatus: PlatformStatus.unsupported,
        notes: {
          'android': 'FCM push notifications with background handling',
          'ios': 'FCM push notifications via APNs',
          'windows': 'Not supported - in-app status updates used instead',
        },
      ),
    };
  }

  /// Audits permission handling across platforms
  Future<Map<String, PlatformCompatibility>> auditPermissions() async {
    Get.log('CompatibilityAuditor: Auditing permissions');

    return {
      'Camera Permission': PlatformCompatibility(
        featureName: 'Camera Permission',
        androidStatus: PlatformStatus.supported,
        iosStatus: PlatformStatus.supported,
        windowsStatus: PlatformStatus.unsupported,
        notes: {
          'android': 'Runtime camera permission for QR scanning',
          'ios': 'Runtime camera permission for QR scanning',
          'windows': 'Not applicable - no camera features',
        },
      ),
      'Storage Permission': PlatformCompatibility(
        featureName: 'Storage Permission',
        androidStatus: PlatformStatus.platformSpecific,
        iosStatus: PlatformStatus.supported,
        windowsStatus: PlatformStatus.unsupported,
        notes: {
          'android':
              'API 33+: READ_MEDIA_* permissions; API <33: READ_EXTERNAL_STORAGE',
          'ios': 'Handled through document picker - no explicit permission needed',
          'windows': 'Not applicable - standard file picker used',
        },
      ),
      'Notification Permission': PlatformCompatibility(
        featureName: 'Notification Permission',
        androidStatus: PlatformStatus.platformSpecific,
        iosStatus: PlatformStatus.supported,
        windowsStatus: PlatformStatus.unsupported,
        notes: {
          'android': 'POST_NOTIFICATIONS required for API 33+ (Android 13+)',
          'ios': 'Notification permission requested at runtime',
          'windows': 'Not applicable - no notification features',
        },
      ),
    };
  }

  /// Audits local database compatibility across platforms
  Future<Map<String, PlatformCompatibility>> auditDatabase() async {
    Get.log('CompatibilityAuditor: Auditing database');

    return {
      'Local Database (Drift)': PlatformCompatibility(
        featureName: 'Local Database (Drift)',
        androidStatus: PlatformStatus.supported,
        iosStatus: PlatformStatus.supported,
        windowsStatus: PlatformStatus.supported,
        notes: {
          'android': 'SQLite with sqlite3_flutter_libs for native support',
          'ios': 'SQLite with sqlite3_flutter_libs for native support',
          'windows': 'SQLite with appropriate Windows bindings',
        },
      ),
      'Database Migrations': PlatformCompatibility(
        featureName: 'Database Migrations',
        androidStatus: PlatformStatus.supported,
        iosStatus: PlatformStatus.supported,
        windowsStatus: PlatformStatus.supported,
        notes: {
          'all': 'Database migrations execute consistently across all platforms',
        },
      ),
    };
  }

  /// Audits device and network info plugin compatibility
  Future<Map<String, PlatformCompatibility>> auditDeviceAndNetworkInfo() async {
    Get.log('CompatibilityAuditor: Auditing device and network info');

    return {
      'Device Info': PlatformCompatibility(
        featureName: 'Device Info',
        androidStatus: PlatformStatus.supported,
        iosStatus: PlatformStatus.supported,
        windowsStatus: PlatformStatus.supported,
        notes: {
          'all': 'Device information available on all platforms',
        },
      ),
      'Network Info': PlatformCompatibility(
        featureName: 'Network Info',
        androidStatus: PlatformStatus.supported,
        iosStatus: PlatformStatus.supported,
        windowsStatus: PlatformStatus.supported,
        notes: {
          'all': 'Network information available on all platforms',
        },
      ),
    };
  }
}

/// Represents the compatibility status of a feature on a specific platform
enum PlatformStatus {
  /// Feature is fully supported with no limitations
  supported,

  /// Feature requires platform-specific implementation or has limitations
  platformSpecific,

  /// Feature is not available on this platform
  unsupported,

  /// Feature has not been tested on this platform
  untested,
}

/// Represents the compatibility information for a single feature
class PlatformCompatibility {
  final String featureName;
  final PlatformStatus androidStatus;
  final PlatformStatus iosStatus;
  final PlatformStatus windowsStatus;
  final Map<String, String> notes;

  PlatformCompatibility({
    required this.featureName,
    required this.androidStatus,
    required this.iosStatus,
    required this.windowsStatus,
    required this.notes,
  });

  /// Converts to JSON representation
  Map<String, dynamic> toJson() {
    return {
      'featureName': featureName,
      'android': {
        'status': androidStatus.name,
        'note': notes['android'] ?? notes['all'] ?? '',
      },
      'ios': {
        'status': iosStatus.name,
        'note': notes['ios'] ?? notes['all'] ?? '',
      },
      'windows': {
        'status': windowsStatus.name,
        'note': notes['windows'] ?? notes['all'] ?? '',
      },
    };
  }

  /// Gets the status emoji for display
  String _getStatusEmoji(PlatformStatus status) {
    switch (status) {
      case PlatformStatus.supported:
        return '✅';
      case PlatformStatus.platformSpecific:
        return '⚠️';
      case PlatformStatus.unsupported:
        return '❌';
      case PlatformStatus.untested:
        return '❓';
    }
  }

  /// Gets the status text for display
  String _getStatusText(PlatformStatus status) {
    switch (status) {
      case PlatformStatus.supported:
        return 'Supported';
      case PlatformStatus.platformSpecific:
        return 'Platform-Specific';
      case PlatformStatus.unsupported:
        return 'Unsupported';
      case PlatformStatus.untested:
        return 'Untested';
    }
  }

  /// Generates a markdown table row for this feature
  String toMarkdownRow() {
    final androidEmoji = _getStatusEmoji(androidStatus);
    final iosEmoji = _getStatusEmoji(iosStatus);
    final windowsEmoji = _getStatusEmoji(windowsStatus);

    final androidText = _getStatusText(androidStatus);
    final iosText = _getStatusText(iosStatus);
    final windowsText = _getStatusText(windowsStatus);

    final androidNote = notes['android'] ?? notes['all'] ?? '';
    final iosNote = notes['ios'] ?? notes['all'] ?? '';
    final windowsNote = notes['windows'] ?? notes['all'] ?? '';

    return '| $featureName | $androidEmoji $androidText | $iosEmoji $iosText | $windowsEmoji $windowsText | Android: $androidNote; iOS: $iosNote; Windows: $windowsNote |';
  }
}

/// Represents a complete feature compatibility matrix
class FeatureMatrix {
  final Map<String, PlatformCompatibility> features;

  FeatureMatrix({required this.features});

  /// Generates a markdown report of the feature matrix
  String generateMarkdownReport() {
    final buffer = StringBuffer();

    buffer.writeln('# UniShare Feature Compatibility Matrix');
    buffer.writeln();
    buffer.writeln(
        'This document provides a comprehensive overview of feature compatibility across Android, iOS, and Windows platforms.');
    buffer.writeln();
    buffer.writeln('## Legend');
    buffer.writeln();
    buffer.writeln('- ✅ **Supported**: Feature is fully supported');
    buffer.writeln(
        '- ⚠️ **Platform-Specific**: Feature requires special implementation or has limitations');
    buffer.writeln('- ❌ **Unsupported**: Feature is not available');
    buffer.writeln('- ❓ **Untested**: Feature has not been tested');
    buffer.writeln();
    buffer.writeln('## Feature Matrix');
    buffer.writeln();
    buffer.writeln(
        '| Feature | Android | iOS | Windows | Notes |');
    buffer.writeln(
        '|---------|---------|-----|---------|-------|');

    // Sort features by name for consistent output
    final sortedFeatures = features.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    for (final entry in sortedFeatures) {
      buffer.writeln(entry.value.toMarkdownRow());
    }

    buffer.writeln();
    buffer.writeln('## Summary');
    buffer.writeln();
    buffer.writeln('Total features analyzed: ${features.length}');
    buffer.writeln();

    // Count features by status for each platform
    final androidSupported = features.values
        .where((f) => f.androidStatus == PlatformStatus.supported)
        .length;
    final iosSupported = features.values
        .where((f) => f.iosStatus == PlatformStatus.supported)
        .length;
    final windowsSupported = features.values
        .where((f) => f.windowsStatus == PlatformStatus.supported)
        .length;

    buffer.writeln('### Platform Support Summary');
    buffer.writeln();
    buffer.writeln(
        '- **Android**: $androidSupported/${features.length} features fully supported');
    buffer.writeln(
        '- **iOS**: $iosSupported/${features.length} features fully supported');
    buffer.writeln(
        '- **Windows**: $windowsSupported/${features.length} features fully supported');

    return buffer.toString();
  }

  /// Generates a JSON report of the feature matrix
  String generateJSONReport() {
    final data = {
      'generatedAt': DateTime.now().toIso8601String(),
      'totalFeatures': features.length,
      'features': features.map((key, value) => MapEntry(key, value.toJson())),
    };

    return const JsonEncoder.withIndent('  ').convert(data);
  }
}
