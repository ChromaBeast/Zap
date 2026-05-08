part of 'compatibility_auditor.dart';

extension CompatibilityAuditorLocal on CompatibilityAuditor {
  /// Audits file system functionality across platforms
  Future<Map<String, PlatformCompatibility>> auditFileSystem() async {
    AppResources.log('CompatibilityAuditor: Auditing file system');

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
          'windows':
              'Limited support - standard file picker used as alternative',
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
    AppResources.log('CompatibilityAuditor: Auditing notifications');

    return {
      'Local Notifications': PlatformCompatibility(
        featureName: 'Local Notifications',
        androidStatus: PlatformStatus.supported,
        iosStatus: PlatformStatus.supported,
        windowsStatus: PlatformStatus.supported,
        notes: {
          'android': 'Full local notification support',
          'ios': 'Full local notification support',
          'windows': 'Full local notification support via local_notifier',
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
    AppResources.log('CompatibilityAuditor: Auditing permissions');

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
          'ios':
              'Handled through document picker - no explicit permission needed',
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
    AppResources.log('CompatibilityAuditor: Auditing database');

    return {
      'Local Database (Drift)': PlatformCompatibility(
        featureName: 'Local Database (Drift)',
        androidStatus: PlatformStatus.supported,
        iosStatus: PlatformStatus.supported,
        windowsStatus: PlatformStatus.supported,
        notes: {
          'android': 'SQLite with native sqlite3 package support',
          'ios': 'SQLite with native sqlite3 package support',
          'windows': 'SQLite with appropriate Windows AppModule',
        },
      ),
      'Database Migrations': PlatformCompatibility(
        featureName: 'Database Migrations',
        androidStatus: PlatformStatus.supported,
        iosStatus: PlatformStatus.supported,
        windowsStatus: PlatformStatus.supported,
        notes: {
          'all':
              'Database migrations execute consistently across all platforms',
        },
      ),
    };
  }

  /// Audits device and network info plugin compatibility
  Future<Map<String, PlatformCompatibility>> auditDeviceAndNetworkInfo() async {
    AppResources.log('CompatibilityAuditor: Auditing device and network info');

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
