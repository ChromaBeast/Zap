import 'dart:convert';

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
    buffer.writeln('| Feature | Android | iOS | Windows | Notes |');
    buffer.writeln('|---------|---------|-----|---------|-------|');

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
