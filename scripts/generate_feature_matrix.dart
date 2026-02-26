// ignore_for_file: avoid_print
import 'dart:io';

/// Standalone script to generate feature compatibility matrix
/// This script doesn't require the full app to compile
Future<void> main() async {
  print('═══════════════════════════════════════════════════════');
  print('   UniShare Cross-Platform Compatibility Audit');
  print('═══════════════════════════════════════════════════════');
  print('');

  print('Generating feature compatibility matrix...');
  print('');

  // Generate the feature matrix data
  final matrix = _generateFeatureMatrix();

  // Generate Markdown report
  print('Generating Markdown report...');
  final markdownReport = _generateMarkdownReport(matrix);
  final markdownFile = File('docs/feature_compatibility_matrix.md');
  await markdownFile.create(recursive: true);
  await markdownFile.writeAsString(markdownReport);
  print('✅ Markdown report saved to: ${markdownFile.path}');
  print('');

  // Generate JSON report
  print('Generating JSON report...');
  final jsonReport = _generateJSONReport(matrix);
  final jsonFile = File('docs/feature_compatibility_matrix.json');
  await jsonFile.create(recursive: true);
  await jsonFile.writeAsString(jsonReport);
  print('✅ JSON report saved to: ${jsonFile.path}');
  print('');

  // Print summary
  _printSummary(matrix);

  print('═══════════════════════════════════════════════════════');
  print('');
  print('Audit complete! Check the docs/ directory for detailed reports.');
}

Map<String, Map<String, dynamic>> _generateFeatureMatrix() {
  return {
    // Firebase Services
    'Firebase Auth': {
      'android': {
        'status': 'supported',
        'note': 'Firebase Authentication is fully supported on all platforms'
      },
      'ios': {
        'status': 'supported',
        'note': 'Firebase Authentication is fully supported on all platforms'
      },
      'windows': {
        'status': 'supported',
        'note': 'Firebase Authentication is fully supported on all platforms'
      },
    },
    'Firebase Realtime Database': {
      'android': {
        'status': 'supported',
        'note': 'Full support with offline persistence enabled'
      },
      'ios': {
        'status': 'supported',
        'note': 'Full support with offline persistence enabled'
      },
      'windows': {
        'status': 'platformSpecific',
        'note':
            'Supported but persistence is disabled (not available on Windows)'
      },
    },
    'Firebase Firestore': {
      'android': {
        'status': 'supported',
        'note': 'Firestore is fully supported on all platforms'
      },
      'ios': {
        'status': 'supported',
        'note': 'Firestore is fully supported on all platforms'
      },
      'windows': {
        'status': 'supported',
        'note': 'Firestore is fully supported on all platforms'
      },
    },
    'Firebase Functions': {
      'android': {
        'status': 'supported',
        'note': 'Cloud Functions can be called from all platforms'
      },
      'ios': {
        'status': 'supported',
        'note': 'Cloud Functions can be called from all platforms'
      },
      'windows': {
        'status': 'supported',
        'note': 'Cloud Functions can be called from all platforms'
      },
    },
    'Firebase Messaging': {
      'android': {
        'status': 'supported',
        'note': 'Full FCM support with background notifications'
      },
      'ios': {
        'status': 'supported',
        'note': 'Full FCM support with APNs integration'
      },
      'windows': {
        'status': 'unsupported',
        'note': 'FCM not supported - in-app status updates used as fallback'
      },
    },
    'Firebase App Check': {
      'android': {
        'status': 'supported',
        'note': 'Play Integrity provider used for production'
      },
      'ios': {
        'status': 'supported',
        'note': 'App Attest provider used for production'
      },
      'windows': {
        'status': 'unsupported',
        'note': 'App Check not available on Windows'
      },
    },
    // WebRTC
    'WebRTC P2P Connections': {
      'android': {
        'status': 'supported',
        'note': 'WebRTC peer-to-peer connections work on all platforms'
      },
      'ios': {
        'status': 'supported',
        'note': 'WebRTC peer-to-peer connections work on all platforms'
      },
      'windows': {
        'status': 'supported',
        'note': 'May require Windows Firewall approval on first use'
      },
    },
    'WebRTC File Transfer': {
      'android': {
        'status': 'supported',
        'note': 'File transfers work between any combination of platforms'
      },
      'ios': {
        'status': 'supported',
        'note': 'File transfers work between any combination of platforms'
      },
      'windows': {
        'status': 'supported',
        'note': 'File transfers work between any combination of platforms'
      },
    },
    // QR Module
    'QR Code Scanning': {
      'android': {
        'status': 'supported',
        'note': 'Full camera-based QR scanning with permission handling'
      },
      'ios': {
        'status': 'supported',
        'note': 'Full camera-based QR scanning with permission handling'
      },
      'windows': {
        'status': 'unsupported',
        'note':
            'QR scanning unavailable - manual code entry provided as alternative'
      },
    },
    'QR Code Generation': {
      'android': {
        'status': 'supported',
        'note': 'QR code generation works on all platforms'
      },
      'ios': {
        'status': 'supported',
        'note': 'QR code generation works on all platforms'
      },
      'windows': {
        'status': 'supported',
        'note': 'QR code generation works on all platforms'
      },
    },
    // File System
    'File Picker': {
      'android': {
        'status': 'supported',
        'note': 'Scoped storage support for API 29+'
      },
      'ios': {
        'status': 'supported',
        'note': 'Document picker with app sandbox support'
      },
      'windows': {
        'status': 'supported',
        'note': 'Standard Windows file picker'
      },
    },
    'Share Handler': {
      'android': {
        'status': 'supported',
        'note': 'Full share intent support for receiving files'
      },
      'ios': {
        'status': 'supported',
        'note': 'Share extension support for receiving files'
      },
      'windows': {
        'status': 'platformSpecific',
        'note': 'Limited support - standard file picker used as alternative'
      },
    },
    'File Path Handling': {
      'android': {
        'status': 'supported',
        'note': 'Handles content:// URIs and file:// paths'
      },
      'ios': {'status': 'supported', 'note': 'Handles app sandbox paths'},
      'windows': {
        'status': 'supported',
        'note': 'Handles Windows paths including UNC paths'
      },
    },
    // Notifications
    'Local Notifications': {
      'android': {
        'status': 'supported',
        'note': 'Full local notification support'
      },
      'ios': {'status': 'supported', 'note': 'Full local notification support'},
      'windows': {
        'status': 'supported',
        'note': 'Full local notification support via local_notifier'
      },
    },
    'Push Notifications': {
      'android': {
        'status': 'supported',
        'note': 'FCM push notifications with background handling'
      },
      'ios': {'status': 'supported', 'note': 'FCM push notifications via APNs'},
      'windows': {
        'status': 'unsupported',
        'note': 'Not supported - in-app status updates used instead'
      },
    },
    // Permissions
    'Camera Permission': {
      'android': {
        'status': 'supported',
        'note': 'Runtime camera permission for QR scanning'
      },
      'ios': {
        'status': 'supported',
        'note': 'Runtime camera permission for QR scanning'
      },
      'windows': {
        'status': 'unsupported',
        'note': 'Not applicable - no camera features'
      },
    },
    'Storage Permission': {
      'android': {
        'status': 'platformSpecific',
        'note':
            'API 33+: READ_MEDIA_* permissions; API <33: READ_EXTERNAL_STORAGE'
      },
      'ios': {
        'status': 'supported',
        'note':
            'Handled through document picker - no explicit permission needed'
      },
      'windows': {
        'status': 'unsupported',
        'note': 'Not applicable - standard file picker used'
      },
    },
    'Notification Permission': {
      'android': {
        'status': 'platformSpecific',
        'note': 'POST_NOTIFICATIONS required for API 33+ (Android 13+)'
      },
      'ios': {
        'status': 'supported',
        'note': 'Notification permission requested at runtime'
      },
      'windows': {
        'status': 'unsupported',
        'note': 'Not applicable - no notification features'
      },
    },
    // Database
    'Local Database (Drift)': {
      'android': {
        'status': 'supported',
        'note': 'SQLite with native sqlite3 package support'
      },
      'ios': {
        'status': 'supported',
        'note': 'SQLite with native sqlite3 package support'
      },
      'windows': {
        'status': 'supported',
        'note': 'SQLite with appropriate Windows bindings'
      },
    },
    'Database Migrations': {
      'android': {
        'status': 'supported',
        'note': 'Database migrations execute consistently across all platforms'
      },
      'ios': {
        'status': 'supported',
        'note': 'Database migrations execute consistently across all platforms'
      },
      'windows': {
        'status': 'supported',
        'note': 'Database migrations execute consistently across all platforms'
      },
    },
    // Device & Network Info
    'Device Info': {
      'android': {
        'status': 'supported',
        'note': 'Device information available on all platforms'
      },
      'ios': {
        'status': 'supported',
        'note': 'Device information available on all platforms'
      },
      'windows': {
        'status': 'supported',
        'note': 'Device information available on all platforms'
      },
    },
    'Network Info': {
      'android': {
        'status': 'supported',
        'note': 'Network information available on all platforms'
      },
      'ios': {
        'status': 'supported',
        'note': 'Network information available on all platforms'
      },
      'windows': {
        'status': 'supported',
        'note': 'Network information available on all platforms'
      },
    },
  };
}

String _generateMarkdownReport(Map<String, Map<String, dynamic>> features) {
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
  buffer.writeln();
  buffer.writeln('## Feature Matrix');
  buffer.writeln();
  buffer.writeln('| Feature | Android | iOS | Windows | Notes |');
  buffer.writeln('|---------|---------|-----|---------|-------|');

  for (final entry in features.entries) {
    final featureName = entry.key;
    final platforms = entry.value;

    final androidStatus = platforms['android']!['status'] as String;
    final iosStatus = platforms['ios']!['status'] as String;
    final windowsStatus = platforms['windows']!['status'] as String;

    final androidEmoji = _getStatusEmoji(androidStatus);
    final iosEmoji = _getStatusEmoji(iosStatus);
    final windowsEmoji = _getStatusEmoji(windowsStatus);

    final androidText = _getStatusText(androidStatus);
    final iosText = _getStatusText(iosStatus);
    final windowsText = _getStatusText(windowsStatus);

    final androidNote = platforms['android']!['note'] as String;
    final iosNote = platforms['ios']!['note'] as String;
    final windowsNote = platforms['windows']!['note'] as String;

    buffer.writeln(
        '| $featureName | $androidEmoji $androidText | $iosEmoji $iosText | $windowsEmoji $windowsText | Android: $androidNote; iOS: $iosNote; Windows: $windowsNote |');
  }

  buffer.writeln();
  buffer.writeln('## Summary');
  buffer.writeln();
  buffer.writeln('Total features analyzed: ${features.length}');
  buffer.writeln();

  // Count features by status for each platform
  var androidSupported = 0;
  var iosSupported = 0;
  var windowsSupported = 0;

  for (final feature in features.values) {
    if (feature['android']!['status'] == 'supported') androidSupported++;
    if (feature['ios']!['status'] == 'supported') iosSupported++;
    if (feature['windows']!['status'] == 'supported') windowsSupported++;
  }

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

String _generateJSONReport(Map<String, Map<String, dynamic>> features) {
  final data = {
    'generatedAt': DateTime.now().toIso8601String(),
    'totalFeatures': features.length,
    'features': features,
  };

  // Manual JSON formatting for better readability
  final buffer = StringBuffer();
  buffer.writeln('{');
  buffer.writeln('  "generatedAt": "${data['generatedAt']}",');
  buffer.writeln('  "totalFeatures": ${data['totalFeatures']},');
  buffer.writeln('  "features": {');

  final featureEntries = features.entries.toList();
  for (var i = 0; i < featureEntries.length; i++) {
    final entry = featureEntries[i];
    final isLast = i == featureEntries.length - 1;

    buffer.writeln('    "${entry.key}": {');
    buffer.writeln('      "android": {');
    buffer.writeln('        "status": "${entry.value['android']!['status']}",');
    buffer.writeln('        "note": "${entry.value['android']!['note']}"');
    buffer.writeln('      },');
    buffer.writeln('      "ios": {');
    buffer.writeln('        "status": "${entry.value['ios']!['status']}",');
    buffer.writeln('        "note": "${entry.value['ios']!['note']}"');
    buffer.writeln('      },');
    buffer.writeln('      "windows": {');
    buffer.writeln('        "status": "${entry.value['windows']!['status']}",');
    buffer.writeln('        "note": "${entry.value['windows']!['note']}"');
    buffer.writeln('      }');
    buffer.write('    }');
    if (!isLast) buffer.write(',');
    buffer.writeln();
  }

  buffer.writeln('  }');
  buffer.writeln('}');

  return buffer.toString();
}

String _getStatusEmoji(String status) {
  switch (status) {
    case 'supported':
      return '✅';
    case 'platformSpecific':
      return '⚠️';
    case 'unsupported':
      return '❌';
    default:
      return '❓';
  }
}

String _getStatusText(String status) {
  switch (status) {
    case 'supported':
      return 'Supported';
    case 'platformSpecific':
      return 'Platform-Specific';
    case 'unsupported':
      return 'Unsupported';
    default:
      return 'Untested';
  }
}

void _printSummary(Map<String, Map<String, dynamic>> features) {
  print('═══════════════════════════════════════════════════════');
  print('                    Summary');
  print('═══════════════════════════════════════════════════════');
  print('');

  var androidSupported = 0;
  var androidPlatformSpecific = 0;
  var androidUnsupported = 0;

  var iosSupported = 0;
  var iosPlatformSpecific = 0;
  var iosUnsupported = 0;

  var windowsSupported = 0;
  var windowsPlatformSpecific = 0;
  var windowsUnsupported = 0;

  for (final feature in features.values) {
    // Android
    switch (feature['android']!['status']) {
      case 'supported':
        androidSupported++;
        break;
      case 'platformSpecific':
        androidPlatformSpecific++;
        break;
      case 'unsupported':
        androidUnsupported++;
        break;
    }

    // iOS
    switch (feature['ios']!['status']) {
      case 'supported':
        iosSupported++;
        break;
      case 'platformSpecific':
        iosPlatformSpecific++;
        break;
      case 'unsupported':
        iosUnsupported++;
        break;
    }

    // Windows
    switch (feature['windows']!['status']) {
      case 'supported':
        windowsSupported++;
        break;
      case 'platformSpecific':
        windowsPlatformSpecific++;
        break;
      case 'unsupported':
        windowsUnsupported++;
        break;
    }
  }

  print('Android:');
  print('  ✅ Supported: $androidSupported');
  print('  ⚠️  Platform-Specific: $androidPlatformSpecific');
  print('  ❌ Unsupported: $androidUnsupported');
  print('');

  print('iOS:');
  print('  ✅ Supported: $iosSupported');
  print('  ⚠️  Platform-Specific: $iosPlatformSpecific');
  print('  ❌ Unsupported: $iosUnsupported');
  print('');

  print('Windows:');
  print('  ✅ Supported: $windowsSupported');
  print('  ⚠️  Platform-Specific: $windowsPlatformSpecific');
  print('  ❌ Unsupported: $windowsUnsupported');
  print('');
}
